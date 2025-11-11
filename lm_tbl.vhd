-------------------------------------------------------------------------------
--
-- Filename			: 	lm_tbl.vhd
-- Project			:	VNALite
-- Company			:	
-- Class			: 	
-- Date				: 	2024.12.27
-- Tool version		:	Vivado 2021.2
--
-------------------------------------------------------------------------------
Library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

entity lm_tbl is
	port(
		reset					: in	std_logic;
		clk						: in	std_logic;
		tbl_wen					: in    std_logic;

		-- Zynq => FPGA DMA , Load SPI commands
		m_axis_tready       	: out	std_logic;
		m_axis_tvalid			: in	std_logic;
		m_axis_tlast			: in	std_logic;
		m_axis_tkeep			: in	std_logic_vector(3 downto 0);
		m_axis_tdata			: in	std_logic_vector(31 downto 0);		
		
		dma_set_done			: in	std_logic;
		dma_length				: in	std_logic_vector(15 downto 0);

		mem_wea					: out	std_logic;
		mem_waddra				: out 	std_logic_vector(15 downto 0);
		mem_dina				: out	std_logic_vector(23 downto 0);
		
		chksum_out				: out	std_logic_vector(31 downto 0)
	);	
end lm_tbl;

architecture arch of lm_tbl is

	signal	wrdma_rst_n				: std_logic := '0';
	signal	wrdma_rst_n_p1			: std_logic := '0';
	signal	wrdma_rst_n_p2			: std_logic := '0';	
	
	signal	mem_wrcnt				: std_logic_vector(15 downto 0) := (others => '0');
	signal	wrdma_tready			: std_logic := '0';
	signal	m_axis_tlast_p1			: std_logic := '0';
	signal	chksum					: std_logic_vector(31 downto 0) := (others => '0');
	
	---------------------------------------------------
	-- ILA 
	---------------------------------------------------	

begin

	---------------------------------------------------
	-- Write to DPRAM
	---------------------------------------------------
	-- clk synchronous wr DMA reset 
	process(clk)
	begin
		if rising_edge(clk) then
			wrdma_rst_n 	<= (not reset) and dma_set_done;
			wrdma_rst_n_p1 	<= wrdma_rst_n;
			wrdma_rst_n_p2	<= wrdma_rst_n_p1;
		end if;
	end process;

	process(clk, reset)
	begin
		if rising_edge(clk) then
		
			if (wrdma_rst_n_p2 = '0') then 
				mem_wea			<= '0';
				mem_wrcnt 		<= (others => '0');
				mem_waddra 		<= (others => '0');
				mem_dina 		<= (others => '0');
				wrdma_tready 	<= '0';
				chksum			<= (others => '0');
			else		
				wrdma_tready 	<= '1';
				
				mem_wea 		<= m_axis_tvalid and tbl_wen;
				mem_dina 		<= m_axis_tdata(23 downto 0);
				
				if (m_axis_tvalid = '1') and (dma_set_done = '1') then
					mem_waddra <= mem_wrcnt;
					if (mem_wrcnt < 65535) then
						mem_wrcnt <= mem_wrcnt + 1;
					end if;
				end if;
				
				if (m_axis_tvalid = '1') then
					chksum <= chksum + m_axis_tdata(31 downto 0);
				end if;

			end if;
			
		end if;
	end process;
	
	-- chksum latched
	process(clk, reset)
	begin
		if rising_edge(clk) then
			m_axis_tlast_p1 <= m_axis_tlast;
			
			if (m_axis_tlast_p1 = '1') then
				chksum_out <= chksum;
			end if;
			
		end if;
	end process;
	
	m_axis_tready <= wrdma_tready;

end arch;

