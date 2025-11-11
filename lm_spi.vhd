-----------------------------------------------------
--
-- 	List mode Lmx2595 SPI control
--
-----------------------------------------------------

library ieee ;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity lm_spi is
	port(	
		clk				: in 	std_logic;
		reset			: in 	std_logic;
		lmx_stt			: in	std_logic;
		complt_freq		: out	std_logic;
		sck				: out	std_logic;
		sdi				: out	std_logic;
		sdo				: in	std_logic;
		sen				: out	std_logic;
		wrtbl			: in	std_logic;
		wen				: in	std_logic;
		wraddr			: in	std_logic_vector(15 downto 0);
		wrdata			: in	std_logic_vector(23 downto 0);
		freq_addr		: in	std_logic_vector(11 downto 0);
		att_set			: out	std_logic;
		att_data		: out	std_logic_vector(23 downto 0);
		lmx_readout		: out	std_logic_vector(16 downto 0)
	);
end lm_spi;


architecture arch of lm_spi is

	signal we				: std_logic := '0';
	signal dina				: std_logic_vector(23 downto 0);
	signal addra			: std_logic_vector(15 downto 0);
	signal douta			: std_logic_vector(23 downto 0);
	signal lmx_cnt			: std_logic_vector(9 downto 0)  := (others => '0');
	signal lmx_data			: std_logic_vector(23 downto 0) := (others => '0');
	
	signal set_lmx_p1		: std_logic := '0';
	signal set_lmx_p2 		: std_logic := '0';
	signal set_lmx_p3		: std_logic := '0';
	signal set_lmx_p4		: std_logic := '0';
	signal lmx_set			: std_logic := '0';
	
	signal set_att_p1		: std_logic := '0';
	signal set_att_p2 		: std_logic := '0';
	signal set_att_p3		: std_logic := '0';
	signal set_att_p4		: std_logic := '0';

begin
	
	-- lmxcnt[5-0] : 0-63
	-- lmxcnt[9-6] : 0-13 
	
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				lmx_cnt <= (others => '1');
			else		
				if (lmx_stt = '1') then
					lmx_cnt <= (others => '0');
				else
					if (lmx_cnt(9 downto 0) < 1023) then
						lmx_cnt <= lmx_cnt + 1;
					end if;
				end if;
			end if;
			
			if (lmx_cnt(9 downto 6) < 13 ) then
				if (lmx_cnt(5 downto 0) = 0) then
					set_lmx_p1 <= '1';
				else
					set_lmx_p1 <= '0';
				end if;
			else
				set_lmx_p1 <= '0';
			end if;
			
			set_lmx_p2 <= set_lmx_p1;
			set_lmx_p3 <= set_lmx_p2;
			set_lmx_p4 <= set_lmx_p3;
			
			if (lmx_cnt(9 downto 6) = 13 ) then
				if (lmx_cnt(5 downto 0) = 0) then
					set_att_p1 <= '1';
				else
					set_att_p1 <= '0';
				end if;
			else
				set_att_p1 <= '0';
			end if;
			
			set_att_p2 <= set_att_p1;
			set_att_p3 <= set_att_p2;
			set_att_p4 <= set_att_p3;			
			
		end if;
	end process;	
	
	complt_freq <= set_att_p1;
	lmx_set <= set_lmx_p4;	

	-- multiplex write/read address
	process(clk)
	begin
		if rising_edge(clk) then
			dina <= wrdata;
			
			if (wrtbl = '1') then
				we 	 	<= wen;
				addra 	<= wraddr;
			else		
				we 	 	<= '0';
				addra(15 downto 4) <= freq_addr(11 downto 0);
				addra(3 downto 0)  <= lmx_cnt(9 downto 6);
			end if;
			
			if (set_lmx_p3 = '1') then
				lmx_data(23 downto 0) <= douta(23 downto 0);
			end if;	
	
		end if;
	end process;
	
	-- attenuator control
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				att_set	<= '0';
			else
				att_set <= set_att_p3;
			end if;	
			
			if (reset = '1') then
			    att_data <= (others => '0'); 
			elsif (set_att_p4 = '1') then
				att_data <= douta(23 downto 0);
			end if;				
	
		end if;
	end process;	
	
	U_listtbl : entity work.listtbl
		port map(
			clk					=> clk,
			reset				=> reset,
			we					=> wrtbl,
			addra				=> addra(15 downto 0),	-- p1
			dina				=> dina(23 downto 0),
			douta				=> douta(23 downto 0)	-- p3
		);	
		
		
	U_lmx2595_spi : entity work.lmx2595_spi
		port map(
			clk                 => clk,
			reset				=> reset,
			set					=> lmx_set,
			data				=> lmx_data(23 downto 0),
			sck					=> sck,
			sdi					=> sdi,
			sdo					=> sdo,
			sen					=> sen,
			readout				=> lmx_readout
		);	
	
end arch;

