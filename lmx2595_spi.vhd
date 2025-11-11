library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity lmx2595_spi is
	port(
		clk						: in	std_logic;	-- 100MHz
		reset					: in	std_logic;
		set						: in	std_logic;
		data					: in 	std_logic_vector(23 downto 0);
		sck 					: out 	std_logic;	-- LMK2595 SCK 50MHz
		sdi						: out	std_logic;
		sdo 					: in 	std_logic;	-- MUX_out
		sen 					: out 	std_logic;
		readout					: out 	std_logic_vector(16 downto 0)
	);	
end lmx2595_spi;

architecture arch of lmx2595_spi is

	signal	stb						: std_logic := '0';
	signal	serial_clk				: std_logic;
	signal	clkcnt					: std_logic_vector(2 downto 0);	-- 1/8 clock
	
	signal	spi_data_reg			: std_logic_vector(23 downto 0);	
	signal	spi_shiftcnt			: std_logic_vector(4 downto 0) := (others => '1');
	signal	spi_shift_reg			: std_logic_vector(23 downto 0);
	signal	spi_outen				: std_logic := '0';
	signal  spi_clken				: std_logic := '0';
	
	signal	spi_readout_shift 		: std_logic_vector(15 downto 0);
    signal  busy                    : std_logic := '0';
	
begin

	-- clkcnt			01234567012345670123456701234567012345670123456701234567
	-- clkcnt(2)		....1111....1111....1111....1111....1111....1111....1111
	-- stb				.......1.......1.......1.......1.......1.......1.......1

	-- clkcnt(0)		1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.
	-- stb				1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.

	-- spi_shiftcnt		33333333444444445555555566666666777777778888888899999999
	-- spi_outen		................11111111111111111111111111111111........
	-- not serial_clk	1111....1111....1111....1111....1111....1111....1111....
	-- spi_outen		1111111111111111................................11111111
	-- sck				11111111111111111111....1111....1111....1111....11111111

	
	-- shiftcnt			01234567890123456789012345678901------	
	-- outen			.....111111111111111111111111.........
	-- reg(15)			.....321098765432109876543210.........
	-- sdio				.....Www2109876543210DDDDDDDD.........
	-- sdio				.....Rww2109876543210ZZZZZZZZ.........
	

	-- clock division 
	p_clkcnt : process(clk, reset)
	begin
		if (reset = '1') then
			clkcnt 	<= (others => '0');
			stb 	<= '0';
		elsif (clk = '1' and clk'event) then
			if (clkcnt = "111") then
				clkcnt 	<= (others => '0');
			else
				clkcnt 	<= clkcnt + 1;
			end if;
			
			if (clkcnt(0) = '0') then
				stb 	<= '1';
			else
				stb 	<= '0';
			end if;			
		end if;
	end process;
	
	serial_clk	<= clkcnt(0);

	-- load 24-bits data
	p_load_pll1 : process(clk)
	begin
		if (clk = '1' and clk'event) then
			if (set = '1') then
				spi_data_reg(23 downto 0) 	<= data(23 downto 0);			
			end if;
		end if;
	end process;
	
	-- PLL data shift and output reset
	p_shift_spi_data : process(clk, reset)
	begin
		if (reset = '1') then
			spi_shiftcnt 		<= (others => '1');
			spi_shift_reg		<= (others => '0');
			spi_outen			<= '0';
			spi_clken			<= '0';
			spi_readout_shift 	<= (others => '0');
			busy 				<= '0'; 
		elsif (clk = '1' and clk'event) then
		
			if (set = '1') then
				spi_shiftcnt	<= (others => '0');
				spi_shift_reg	<= (others => '0');
				spi_outen		<= '0';
				busy 			<= '1';
			else 
				if (stb = '1') then
					if (spi_shiftcnt < 31) then 
						spi_shiftcnt	<= spi_shiftcnt + 1;
						busy 			<= '1';
					else
						spi_shiftcnt	<= spi_shiftcnt;
						busy <= '0';
					end if;

					if (spi_shiftcnt = 4 ) then
						spi_shift_reg	<= spi_data_reg;
					else
						spi_shift_reg(23 downto 1)	<= spi_shift_reg(22 downto 0);
						spi_shift_reg(0)			<= '0';	
					end if;

					if ((spi_shiftcnt >= 4) and (spi_shiftcnt < 28)) then   -- 28 = 4 + 24
						spi_outen	<= '1';
					else
						spi_outen	<= '0';
					end if;
					
				end if;	-- stb	

			end if;
			
			-- 1 clk delay to make glitch free SCLK.
			spi_clken <= spi_outen;

			if (set = '1') then
				spi_readout_shift <= (others => '0');
			elsif (spi_outen = '1') then
				if (clkcnt(0) = '1') then
					spi_readout_shift(15 downto 0) <= spi_readout_shift(14 downto 0) & sdo;
				end if;
			end if;		

		end if;
	end process;
	
	readout(16 downto 0) <= busy & spi_readout_shift(15 downto 0); 
	
	-- combinational logic
	process(reset, spi_outen, spi_clken, serial_clk, spi_shift_reg)
	begin
		if (reset = '0') then
			sck 	<= spi_clken and serial_clk;
			sdi 	<= spi_outen and (spi_shift_reg(23));
			sen 	<= not spi_outen;
		else
			sck 	<= '0';
			sdi 	<= '0';
			sen 	<= '1';
		end if;
	end process;
	
end arch;
