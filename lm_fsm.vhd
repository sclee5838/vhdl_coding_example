-----------------------------------------------------
--
-- 	List mode control FSM
--
-----------------------------------------------------

library ieee ;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

entity lm_fsm is
	port(	
		clk				: in 	std_logic;
		reset			: in 	std_logic;
		stt				: in	std_logic;
		lmx_stt			: out	std_logic;
		gzl_cmplt		: out	std_logic;
		complt_freq		: in	std_logic_vector(1 downto 0);
		lmx_lock		: in	std_logic_vector(1 downto 0);
		gzl_stt			: out	std_logic;
		gzl_en			: out	std_logic;
		gzl_done		: in	std_logic_vector(2 downto 0);
		gzl_save		: out	std_logic;
		list_end		: in	std_logic_vector(11 downto 0);
		timeout_limit	: in	std_logic_vector(31 downto 0);
		freq_addr		: out	std_logic_vector(11 downto 0);
		fsm_stat		: out	std_logic_vector(31 downto 0)
	);
end lm_fsm;


architecture FSM of lm_fsm is

    -- define the states of FSM model
    type fsm_state_type is  (	ST_IDLE, 
								ST_LM_START, 
								ST_SET_FREQ, 
								ST_WAIT_SPI_CMPLT,
								ST_WAIT_LMX_UNLOCK,		
								ST_WAIT_LMX_LOCK,
								ST_STT_GZL, 
								ST_DUMMY_16_CYCLE,
								ST_WAIT_GZL_CMPLT,
								ST_GZL_CMPLT, 
								ST_WRITE_GZL,
								ST_LIST_CHECK, 
								ST_NEXT_FREQ,
								ST_LIST_CMPLT, 
								ST_TIMEOUT_ERR,
								ST_UNLOCK_ERR
							);

	signal curr_state		: fsm_state_type;
	
	signal stt_p1			: std_logic := '0';	
	signal stt_p2			: std_logic := '0';	
	signal stt_redge		: std_logic := '0';	
	signal lmx_lock_p1		: std_logic := '0';
	signal lmx_lock_p2		: std_logic := '0';
	signal lmx_lock_p3		: std_logic := '0';
	signal lmx_lock_p4		: std_logic := '0';
	
	signal gzl_done_p1		: std_logic := '0';
	signal gzl_done_p2		: std_logic := '0';
	
	signal complt_listtbl	: std_logic := '0';
	signal freq_ad			: std_logic_vector(11 downto 0);
	
	signal lmx_timeout		: std_logic_vector(31 downto 0) := (others => '0');
	
	signal timeout_err_lat	: std_logic := '0';
	signal unlock_err_lat	: std_logic := '0';
	signal stnum			: integer range 0 to 31;
	signal dummy_cnt		: std_logic_vector(3 downto 0) := (others => '1');
	
	---------------------------------------------------------------------------------------
	-- ILA debug
	---------------------------------------------------------------------------------------
   	component dbg_lm_fsm_ila_0
        port (
            clk                     : in    std_logic;
            probe0                  : in    std_logic;
            probe1                  : in    std_logic_vector(1 downto 0);
            probe2                  : in    std_logic_vector(1 downto 0);
            probe3                  : in    std_logic_vector(11 downto 0);
            probe4                  : in    std_logic_vector(2 downto 0);
            probe5                  : in    std_logic;
            probe6                  : in    std_logic;
            probe7                  : in    std_logic;
            probe8                  : in    std_logic_vector(11 downto 0)
        );
    end component;        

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

	
	-- LMX set frequency start signal
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				lmx_stt <= '0';
			else
				if (curr_state = ST_SET_FREQ) then
					lmx_stt <= '1';
				else
					lmx_stt <= '0';
				end if;
			end if;
		end if;
	end process;
	
	-- Goertzel Completed indication signal
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				gzl_cmplt <= '0';
			else
				if (curr_state = ST_GZL_CMPLT) then
					gzl_cmplt <= '1';
				else
					gzl_cmplt <= '0';
				end if;
			end if;
		end if;
	end process;	
	
	
	-- Goertzel IIR Loop calculation start signal
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				gzl_stt <= '0';
			else
				if (curr_state = ST_STT_GZL) then
					gzl_stt <= '1';
				else
					gzl_stt <= '0';
				end if;
			end if;
		end if;
	end process;	
	
	-- Goertzel IIR Loop enable signal
	process(clk)
	begin
		if rising_edge(clk) then
			if (curr_state = ST_STT_GZL) or 
			   (curr_state = ST_DUMMY_16_CYCLE) or 
			   (curr_state = ST_WAIT_GZL_CMPLT) or 
			   (curr_state = ST_GZL_CMPLT) or 
			   (curr_state = ST_WRITE_GZL) then
				gzl_en <= '1';
			else
				gzl_en <= '0';
			end if;
		end if;
	end process;	
	
	-- Save Goertzel result signal
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				gzl_save <= '0';
			else
				if (curr_state = ST_WRITE_GZL) then
					gzl_save <= '1';
				else
					gzl_save <= '0';
				end if;
			end if;
		end if;
	end process;
	
	-- LMX lock latched signal
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				lmx_lock_p1 <= '0';
				lmx_lock_p2 <= '0';
				lmx_lock_p3 <= '0';
				lmx_lock_p4 <= '0';
			else
				lmx_lock_p1 <= lmx_lock(1) and lmx_lock(0);		-- Wired AND of the Two Freq.Synthesizers
				lmx_lock_p2 <= lmx_lock_p1;
				lmx_lock_p3 <= lmx_lock_p2;
				lmx_lock_p4 <= lmx_lock_p3;
			end if;
		end if;
	end process;
	
	-- Resample gzl_done 
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				gzl_done_p1 <= '0';
				gzl_done_p2 <= '0';
			else
				-- Wired AND of the 3 Goertzel IIR blocks
				gzl_done_p1 <= gzl_done(2) and gzl_done(1) and gzl_done(0);
				gzl_done_p2 <= gzl_done_p1;
			end if;
		end if;
	end process;	
	
	-- LMX lock timeout counter
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				lmx_timeout <= (others => '0');
			else
				if (curr_state = ST_WAIT_LMX_LOCK) then
					if (lmx_timeout < x"ffffffff") then
						lmx_timeout <= lmx_timeout + 1;
					end if;
				else
					lmx_timeout <= (others => '0');
				end if;
			end if;
		end if;
	end process;	
	
	-- timeout error latched
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				timeout_err_lat <= '0';
			else
				if (curr_state = ST_TIMEOUT_ERR) then
					timeout_err_lat <= '1';
				end if;
			end if;
		end if;
	end process;		
	
	-- unlock error latched
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				unlock_err_lat <= '0';
			else
				if (curr_state = ST_UNLOCK_ERR) then
					unlock_err_lat <= '1';
				end if;
			end if;
		end if;
	end process;
	
	-- ST_LM_START
	process(clk)
	begin

		if rising_edge(clk) then
			if (reset = '1') then
				freq_ad(11 downto 0) <= (others => '0');
			else
				if (curr_state = ST_LM_START) then
					freq_ad(11 downto 0) <= (others => '0');
				elsif (curr_state = ST_NEXT_FREQ ) then
					if (freq_ad(11 downto 0) < (list_end(11 downto 0)-1)) then
						freq_ad(11 downto 0) <= freq_ad(11 downto 0) + 1;
					else
						freq_ad(11 downto 0) <= freq_ad(11 downto 0);
					end if;
				end if;
			end if;		

		end if;
	end process; 

	freq_addr(11 downto 0) <= freq_ad(11 downto 0);

	-- List mode completion flag
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				complt_listtbl <= '1';
			else
				if (curr_state = ST_LM_START) then
					complt_listtbl <= '0';
				elsif (curr_state = ST_LIST_CHECK ) then
					if (freq_ad(11 downto 0) = (list_end(11 downto 0)-1)) then
						complt_listtbl <= '1';
					end if;
				end if;
			end if;		

		end if;
	end process;
	
	-- dummy 16 cycle counter
	process(clk)
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				dummy_cnt <= (others => '1');
			else
				if (curr_state = ST_STT_GZL) then
					dummy_cnt <= (others => '0');
				else
					if (dummy_cnt < 15) then
						dummy_cnt <= dummy_cnt + 1;
					end if;
				end if;
			end if;		

		end if;
	end process;
	
	-- FSM
    p_curr_state: process(clk)
    begin
		if rising_edge(clk) then
			if (reset = '1') then
				curr_state 	<= ST_IDLE;
				stnum <= 31;
			
			elsif (stt_redge = '1') then
				curr_state	<= ST_LM_START;
				stnum <= 30;
				
			else
				case curr_state is

					when ST_IDLE =>	
						curr_state <= ST_IDLE;
						stnum <= 0;

					when ST_LM_START =>		-- List Mode start
						curr_state <= ST_SET_FREQ;
						stnum <= 1;

					when ST_SET_FREQ =>	
						curr_state <= ST_WAIT_SPI_CMPLT;
						stnum <= 2;
						
					when ST_WAIT_SPI_CMPLT =>	
						if (complt_freq(1 downto 0) = "11") then
							curr_state <= ST_WAIT_LMX_UNLOCK;
						end if;
						stnum <= 3;

					when ST_WAIT_LMX_UNLOCK =>	
						if (lmx_lock_p4 = '0') then
							curr_state <= ST_WAIT_LMX_LOCK;
						end if;
						stnum <= 4;						
						
					when ST_WAIT_LMX_LOCK => 
						if (lmx_lock_p4 = '1') then
							curr_state <= ST_STT_GZL;
						elsif (lmx_timeout > timeout_limit) then
							curr_state <= ST_TIMEOUT_ERR;
						end if;
						stnum <= 5;
						
					when ST_STT_GZL =>
						if (lmx_lock_p4 = '1') then
							curr_state <= ST_DUMMY_16_CYCLE;
						else
							curr_state <= ST_UNLOCK_ERR;
						end if;
						stnum <= 6;
						
					when ST_DUMMY_16_CYCLE =>
						if (lmx_lock_p4 = '1') then
							if (dummy_cnt >= 15) then
								curr_state <= ST_WAIT_GZL_CMPLT;
							end if;
						else
							curr_state <= ST_UNLOCK_ERR;
						end if;
						stnum <= 7;						
						
					when ST_WAIT_GZL_CMPLT =>
						if (lmx_lock_p4 = '1') then
							if (gzl_done_p2 = '1') then
								curr_state <= ST_GZL_CMPLT;
							end if;
						else
							curr_state <= ST_UNLOCK_ERR;
						end if;
						
						stnum <= 8;
					
					when ST_GZL_CMPLT =>
						curr_state <= ST_WRITE_GZL;
						stnum <= 9;
						
					when ST_WRITE_GZL =>
						curr_state <= ST_LIST_CHECK;
						stnum <= 10;
						
					when ST_LIST_CHECK =>
						if (freq_ad(11 downto 0) >= (list_end(11 downto 0)-1)) then
							curr_state <= ST_IDLE;
						else
							curr_state <= ST_NEXT_FREQ;
						end if;
						stnum <= 11;
						
					when ST_NEXT_FREQ =>
						curr_state <= ST_SET_FREQ;
						stnum <= 12;
						
					when ST_TIMEOUT_ERR => 
						curr_state <= ST_IDLE;
						stnum <= 13;
						
					when ST_UNLOCK_ERR => 
						curr_state <= ST_IDLE;
						stnum <= 14;
						
					when others =>		-- invalid state
						curr_state <= ST_IDLE;
						stnum <= 15;

				end case;

			end if;
			
		end if;
		
    end process p_curr_state;
	
	
	-- Status output
	
	fsm_stat(0)				<= complt_listtbl;
	fsm_stat(1)				<= timeout_err_lat;
	fsm_stat(2)				<= unlock_err_lat;
	fsm_stat(7 downto 3)	<= (others => '0');
	fsm_stat(19 downto 8) 	<= freq_ad(11 downto 0);
	fsm_stat(24 downto 20) 	<= conv_std_logic_vector(stnum, 5);
	fsm_stat(31 downto 25)	<= (others => '0');
	

--	---------------------------------------------------------------------------------------
--	-- ILA debug
--	---------------------------------------------------------------------------------------
--   	U_dbg_lm_fsm_ila_0 : dbg_lm_fsm_ila_0
--        port map(
--            clk                     => clk,
--            probe0                  => stt,
--            probe1                  => complt_freq(1 downto 0),
--            probe2                  => lmx_lock(1 downto 0),
--            probe3                  => list_end(11 downto 0),
--            probe4                  => gzl_done(2 downto 0),
--            probe5                  => complt_listtbl,
--            probe6                  => timeout_err_lat,
--            probe7                  => unlock_err_lat,
--            probe8                  => freq_ad(11 downto 0)
--        );
    

end FSM;

