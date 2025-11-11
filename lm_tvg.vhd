-----------------------------------------------------
--
-- 	Test vector generator control
--
-----------------------------------------------------

library ieee ;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

entity lm_tvg is
	port(	
		clk					: in 	std_logic;	-- 3FS ADC clock
		--aclk				: in 	std_logic;	-- 100MHz PL clock
		reset				: in	std_logic;
		stt					: in	std_logic;	-- @aclk List mode start
		lmx_stt				: in	std_logic;	-- @aclk
		gzl_cmplt			: in	std_logic;	-- @aclk
		freq_addr			: in	std_logic_vector(11 downto 0); -- @aclk
		ifbw				: in	std_logic_vector(2 downto 0);
		tvg_reset			: out	std_logic;
		tvg_start       	: out	std_logic;
		tvg_length_words   	: out	std_logic_vector(27 downto 0);
		tvg_start_addr		: out	std_logic_vector(27 downto 0)
	);
end lm_tvg;

architecture arch of lm_tvg is

	signal stt_p1			: std_logic := '0';	
	signal stt_p2			: std_logic := '0';	
	signal stt_redge		: std_logic := '0';	
--	signal stt_aclk_p1 		: std_logic := '0';
--	signal stt_aclk_p2		: std_logic := '0';
--	signal stt_aclk_redge	: std_logic := '0';
	signal rdcnt			: std_logic_vector(1 downto 0) := "00";
	signal lmx_stt_r1		: std_logic := '0';
	signal lmx_stt_r2		: std_logic := '0';
	signal lmx_stt_r3		: std_logic := '0';
	signal lmx_stt_clk		: std_logic := '0';
	signal tvb_stt_r1		: std_logic := '0';
	signal tvb_stt_r2		: std_logic := '0';
	signal tvb_stt_r3		: std_logic := '0';
	signal tvb_stt_clk		: std_logic := '0';	
	
	signal t_stt			: std_logic := '0';
	signal t_stt_p1			: std_logic := '0';
	
	signal lmx_stt_dly_cnt	: std_logic_vector(8 downto 0) := (others => '1');	
	signal tvg_reset_reg    : std_logic := '0';
	signal tvg_reset_reg_p1 : std_logic := '0';
	signal tvg_reset_reg_p2 : std_logic := '0';
	signal tvg_reset_reg_p3 : std_logic := '0';

begin


	-- start signal rising edge
	process(clk)
	begin
		if rising_edge(clk) then
			stt_p1 		<= stt;
			stt_p2 		<= stt_p1;
			stt_redge	<= stt_p1 and (not stt_p2);
		end if;
	end process;
	
--	-- start signal rising edge -- @aclk
--	process(aclk)
--	begin
--		if rising_edge(aclk) then
--			stt_aclk_p1 	<= stt;
--			stt_aclk_p2		<= stt_aclk_p1;
--			stt_aclk_redge	<= stt_aclk_p1 and (not stt_aclk_p2);
--		end if;
--	end process;	


	-- align AD clock
	process(clk, lmx_stt)
	begin
		if (lmx_stt = '1') then
			lmx_stt_r1 	<= '0';
		elsif rising_edge(clk) then
			lmx_stt_r1 	<= '1';
		end if;
	end process;
	
	process(clk)
	begin
		if rising_edge(clk) then
			lmx_stt_r2 	<= lmx_stt_r1;
			lmx_stt_r3 	<= lmx_stt_r2;
			lmx_stt_clk <= lmx_stt_r2 and (not lmx_stt_r3);
		end if;
	end process;

	-- lmx_stt delay  counter 
	-- give some time interval before the assertion tvg-reset
	process(clk, reset)
	begin
		if (reset = '1') then
			lmx_stt_dly_cnt <= (others => '1');
		elsif rising_edge(clk) then
			if (lmx_stt_clk = '1') then
				lmx_stt_dly_cnt <= (others => '0');
			else
				if (lmx_stt_dly_cnt < 511) then
					lmx_stt_dly_cnt <= lmx_stt_dly_cnt + 1;
				end if;
			end if;
		end if;
	end process;
	
	-- tvg reset
	process(clk)
	begin
		if rising_edge(clk) then
			if (lmx_stt_dly_cnt = 440) then
				tvg_reset_reg <= '1';
			else
				tvg_reset_reg <= '0';
			end if;
			
			tvg_reset_reg_p1 <= tvg_reset_reg;
			tvg_reset_reg_p2 <= tvg_reset_reg_p1;
			tvg_reset_reg_p3 <= tvg_reset_reg_p2;
			
			tvg_reset <= tvg_reset_reg or tvg_reset_reg_p1 or tvg_reset_reg_p2 or tvg_reset_reg_p3;
			
		end if;
	end process;
	
	-- tvg start
	process(clk, reset)
	begin
		if (reset = '1') then
			tvg_start 	<= '0';
		elsif rising_edge(clk) then
			if (lmx_stt_dly_cnt = 510) then
				tvg_start 	<= '1';
			--elsif ((gzl_cmplt = '1') or (stt_aclk_redge = '1')) then
			elsif ((gzl_cmplt = '1') or (stt_redge = '1')) then
				tvg_start 	<= '0';
			end if;
		end if;
	end process;	
	
	-- tvg only support 100kHz or 10kHz
	process(clk)
	begin
		if rising_edge(clk) then
			if (ifbw = 0) then 	-- 100kHz
				tvg_length_words 	<= conv_std_logic_vector(512, 28);	--> 400
			else  				-- 10kHz
				tvg_length_words 	<= conv_std_logic_vector(4096, 28);	--> 4000
			end if;
		end if;
	end process;
	
	-- tvg only support 100kHz or 10kHz
	process(clk)
	begin
		if rising_edge(clk) then
			if (ifbw = 0) then 	-- 100kHz
				tvg_start_addr(27 downto 21)	<= (others => '0');
				tvg_start_addr(20 downto 9)		<= freq_addr(11 downto 0);
				tvg_start_addr(8 downto 0)		<= (others => '0');
			else
				tvg_start_addr(27 downto 24)	<= (others => '0');
				tvg_start_addr(23 downto 12)	<= freq_addr(11 downto 0);
				tvg_start_addr(11 downto 0)		<= (others => '0');
			end if;
		end if;
	end process;	

end arch;

