-------------------------------------------------------------------------------
--
-- Filename			: 	vna_core.vhd
-- Project			:	VNALite
-- Date				: 	2025.01.06
-- Tool version		:	Vivado 2021.2
--
-------------------------------------------------------------------------------
Library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

Library UNISIM;
use UNISIM.vcomponents.all;
	
entity vna_core is
	generic (
		-- Users to add parameters here
		-- User parameters ends
		-- Do not modify the parameters beyond this line
		-- Parameters of Axi Slave Bus Interface S00_AXI
		C_SCMB_AXI_DATA_WIDTH		: integer	:= 32;
		C_SCMB_AXI_ADDR_WIDTH		: integer	:= 8
	);
	port(
		sCMB_axi_aclk				: in 	std_logic;
		sCMB_axi_aresetn			: in 	std_logic;
		sCMB_axi_awaddr				: in 	std_logic_vector(C_SCMB_AXI_ADDR_WIDTH-1 downto 0);
		sCMB_axi_awprot				: in 	std_logic_vector(2 downto 0);
		sCMB_axi_awvalid			: in 	std_logic;
		sCMB_axi_awready			: out 	std_logic;
		sCMB_axi_wdata				: in 	std_logic_vector(C_SCMB_AXI_DATA_WIDTH-1 downto 0);
		sCMB_axi_wstrb				: in 	std_logic_vector((C_SCMB_AXI_DATA_WIDTH/8)-1 downto 0);
		sCMB_axi_wvalid				: in 	std_logic;
		sCMB_axi_wready				: out 	std_logic;
		sCMB_axi_bresp				: out 	std_logic_vector(1 downto 0);
		sCMB_axi_bvalid				: out 	std_logic;
		sCMB_axi_bready				: in 	std_logic;
		sCMB_axi_araddr				: in 	std_logic_vector(C_SCMB_AXI_ADDR_WIDTH-1 downto 0);
		sCMB_axi_arprot				: in 	std_logic_vector(2 downto 0);
		sCMB_axi_arvalid			: in 	std_logic;
		sCMB_axi_arready			: out 	std_logic;
		sCMB_axi_rdata				: out 	std_logic_vector(C_SCMB_AXI_DATA_WIDTH-1 downto 0);
		sCMB_axi_rresp				: out 	std_logic_vector(1 downto 0);
		sCMB_axi_rvalid				: out 	std_logic;
		sCMB_axi_rready				: in 	std_logic;
		
		clk                     	: in    std_logic;	-- 120MHz
		reset_n						: in	std_logic;
		aclk						: in	std_logic;
		aclk_reset_n            	: in    std_logic;
		pl_clk1                     : in    std_logic;  -- 125MHz
		
		------------------------------------------	
		--  Frequency Synthesizer SPI control
		------------------------------------------
		fs1_ctrl_sel        		: out   std_logic;    -- 0 = AXI QSPI,    1 = Custom SPI engine  
        fs1_sck             		: out   std_logic;
        fs1_sdi             		: out   std_logic;
        fs1_sen             		: out   std_logic;
		fs1_sdo						: in	std_logic;
		fs1_att_ctrl				: out   std_logic_vector(5 downto 0);
		fs2_ctrl_sel        		: out   std_logic;    -- 0 = AXI QSPI,    1 = Custom SPI engine  
        fs2_sck             		: out   std_logic;
        fs2_sdi             		: out   std_logic;
        fs2_sen             		: out   std_logic;
		fs2_sdo						: in	std_logic;
		fs2_att_ctrl				: out   std_logic_vector(5 downto 0);
	
		------------------------------------------	
		--  AD input
		------------------------------------------			
		adclk1						: in	std_logic;
		adclk2						: in	std_logic;
		adclk3						: in	std_logic;
		adclk4						: in	std_logic;
		ad1							: in	std_logic_vector(15 downto 0);
		ad2							: in	std_logic_vector(15 downto 0);
		ad3							: in	std_logic_vector(15 downto 0);
		ad4							: in	std_logic_vector(15 downto 0);	
		
		-----------------------------------------------------
		--  DDR4 MIG interface
		-----------------------------------------------------
		ddr_ui_clk					: in	std_logic;
		ddr_ui_clk_sync_rst			: in	std_logic;
		ddr_init_cal_done       	: in	std_logic;
		ddr_app_addr            	: out	std_logic_vector(27 downto 0);
		ddr_app_cmd             	: out	std_logic_vector(2 downto 0);
		ddr_app_en              	: out	std_logic;
		ddr_app_wdf_data        	: out	std_logic_vector(127 downto 0);
		ddr_app_wdf_mask        	: out	std_logic_vector(15 downto 0);
		ddr_app_wdf_end         	: out	std_logic;
		ddr_app_wdf_wren        	: out	std_logic;
		ddr_app_rd_data         	: in	std_logic_vector(127 downto 0);
		ddr_app_rd_data_end     	: in	std_logic;
		ddr_app_rd_data_valid   	: in	std_logic;
		ddr_app_rdy             	: in	std_logic;
		ddr_app_wdf_rdy         	: in	std_logic;
		ddr_addn_ui_clkout1			: in	std_logic;	-- 100MHz
		ddr_addn_ui_clkout2			: in	std_logic;	-- 100MHz
		ddr_addn_ui_clkout3			: in	std_logic;	-- 300MHz	

		------------------------------------------ 
		-- List Mode Table DMA (ldma) interface
		------------------------------------------ 		
		ldma1_tready      			: out	std_logic;
		ldma1_tvalid				: in	std_logic;
		ldma1_tlast					: in	std_logic;
		ldma1_tkeep					: in	std_logic_vector(3 downto 0);
		ldma1_tdata					: in	std_logic_vector(31 downto 0);
		
		ldma2_tready      			: out	std_logic;
		ldma2_tvalid				: in	std_logic;
		ldma2_tlast					: in	std_logic;
		ldma2_tkeep					: in	std_logic_vector(3 downto 0);
		ldma2_tdata					: in	std_logic_vector(31 downto 0);

		------------------------------------------ 
		-- Goertzel Result DMA (gdma) interface
		------------------------------------------		
		gdma1_tready      			: in	std_logic;
		gdma1_tvalid				: out	std_logic;
		gdma1_tlast					: out	std_logic;
		gdma1_tkeep					: out	std_logic_vector(7 downto 0);
		gdma1_tdata					: out	std_logic_vector(63 downto 0);
	
		gdma2_tready      			: in	std_logic;
		gdma2_tvalid				: out	std_logic;
		gdma2_tlast					: out	std_logic;
		gdma2_tkeep					: out	std_logic_vector(7 downto 0);
		gdma2_tdata					: out	std_logic_vector(63 downto 0);
	
		gdma3_tready      			: in	std_logic;
		gdma3_tvalid				: out	std_logic;
		gdma3_tlast					: out	std_logic;
		gdma3_tkeep					: out	std_logic_vector(7 downto 0);
		gdma3_tdata					: out	std_logic_vector(63 downto 0);
		
		------------------------------------------ 
		-- Test Vector using DDR Mode DMA (tdma) interface
		------------------------------------------ 		
		tdma_tready      			: out	std_logic;
		tdma_tvalid				    : in	std_logic;
		tdma_tlast					: in	std_logic;
		tdma_tkeep					: in	std_logic_vector(7 downto 0);
		tdma_tdata					: in	std_logic_vector(63 downto 0);				
		
		-----------------------------------------------------
		-- IQ capture DMA interface
		-----------------------------------------------------
		--iqcapt_tready       		: in	std_logic;
		--iqcapt_tvalid				: out	std_logic;
		--iqcapt_tlast				: out	std_logic;
		--iqcapt_tkeep				: out	std_logic_vector(7 downto 0);
		--iqcapt_tdata				: out	std_logic_vector(63 downto 0);
		
		-----------------------------------------------------
		-- direct capture DMA interface
		-----------------------------------------------------
		d_capt_tready       		: in	std_logic;
		d_capt_tvalid				: out	std_logic;
		d_capt_tlast				: out	std_logic;
		d_capt_tkeep				: out	std_logic_vector(7 downto 0);
		d_capt_tdata				: out	std_logic_vector(63 downto 0);
		
		-----------------------------------------------------
		-- peripheral interface
		-----------------------------------------------------
		afe_rst_n                   : out   std_logic;
		hw_ver						: in	std_logic_vector(3 downto 0);
		peri_ctrl                   : out   std_logic_vector(31 downto 0);
		tpout						: out	std_logic_vector(3 downto 0)
     
	);	
end vna_core;

architecture arch of vna_core is

    signal  main_stat                   : std_logic_vector(31 downto 0);
    signal  main_ctrl                   : std_logic_vector(31 downto 0);
    signal  build_num                   : std_logic_vector(11 downto 0);

    signal  reset                       : std_logic := '0';
    signal  pl_master_rst               : std_logic := '0';
    signal  reset_stat                  : std_logic := '0';	
	signal	cdc_reset					: std_logic;
	signal	lm_reset					: std_logic;
	signal	lm_stt						: std_logic;
	signal  win_bypass                  : std_logic;
	signal  rd_mode                     : std_logic;
	
	signal  sel                         : std_logic_vector(5 downto 0);
	signal	list_end					: std_logic_vector(11 downto 0);
	signal	timeout_limit				: std_logic_vector(31 downto 0);
	signal	fsm_stat					: std_logic_vector(31 downto 0);	
	signal	chksum1						: std_logic_vector(31 downto 0);
	signal	chksum2						: std_logic_vector(31 downto 0);
	signal	gzl_coeff					: std_logic_vector(31 downto 0);
	signal	ifbw						: std_logic_vector(2 downto 0);
	signal	mif_ctrl1					: std_logic_vector(31 downto 0);
	signal	mif_ctrl2					: std_logic_vector(31 downto 0);
	signal	mif_stat					: std_logic_vector(31 downto 0);
	signal	ldma_ctrl         			: std_logic_vector(31 downto 0);
	signal	gdma_ctrl         			: std_logic_vector(31 downto 0);

	signal	wrtbl1						: std_logic;
	signal	wrtbl2						: std_logic;
	signal	ldma1_set_done      		: std_logic;
	signal	ldma2_set_done      		: std_logic;
	signal	ldma_length					: std_logic_vector(15 downto 0);
	signal	gdma1_set_done				: std_logic;
	signal	gdma2_set_done				: std_logic;
	signal	gdma3_set_done				: std_logic;
	signal	gdma_length					: std_logic_vector(15 downto 0);
	
	signal  gzl1_stat                   : std_logic_vector(15 downto 0);
	signal  gzl2_stat                   : std_logic_vector(15 downto 0);
	signal  gzl3_stat                   : std_logic_vector(15 downto 0);
	
	signal  rd_stb                      : std_logic;
	signal  rd_stb_p1                   : std_logic;
	signal  rd_stb_p2                   : std_logic;
	signal  rd_stb_redge                : std_logic;
	signal	r1L, r1H					: std_logic_vector(31 downto 0);
	signal	r2L, r2H					: std_logic_vector(31 downto 0);
	signal	r3L, r3H					: std_logic_vector(31 downto 0);
    
	signal 	d_capt_ctrl1				: std_logic_vector(31 downto 0);
	signal 	d_capt_ctrl2				: std_logic_vector(31 downto 0);
	signal 	d_capt_stat					: std_logic_vector(31 downto 0);
	
	signal  cdma_rst                  	: std_logic;
	signal 	cdma_set_done				: std_logic;
	signal 	cdma_sel					: std_logic;
	signal	cdma_length					: std_logic_vector(31 downto 0);
	signal	cdma_fullness				: std_logic_vector(13 downto 0);
	signal  cdma_stt_pos             	: std_logic_vector(11 downto 0);

	signal	capt_start               	: std_logic;
	signal	capt_stb                 	: std_logic;
	signal	capt_data                	: std_logic_vector(63 downto 0);
				
	signal  tvg_ctrl				    : std_logic_vector(31 downto 0);
	signal  dbg_ctrl                    : std_logic_vector(7 downto 0);
	   
	-----------------------------------------------------------
	--  debug ila
	-----------------------------------------------------------
    component dbg_vna_core_ila_0
        port (
            clk                         : in    std_logic;
            probe0                      : in    std_logic;  
            probe1                      : in    std_logic; 
            probe2                      : in    std_logic_vector(31 downto 0); 
            probe3                      : in    std_logic_vector(31 downto 0)
        );
    end component;

begin

	--============================================================
	-- FPGA build number
	--============================================================ 
	U_revision_number : entity work.revision_number
		port map(
			clock						=> aclk						,
			data_out					=> build_num
		);

	--============================================================
	-- PL control
	--============================================================
	U_vna_pl_ctrl : entity work.vna_pl_ctrl
		generic map(
			C_S00_AXI_DATA_WIDTH		=> C_SCMB_AXI_DATA_WIDTH	,
			C_S00_AXI_ADDR_WIDTH		=> C_SCMB_AXI_ADDR_WIDTH
		)	
		port map(	
			s00_axi_aclk				=> sCMB_axi_aclk			,
			s00_axi_aresetn				=> sCMB_axi_aresetn			,
			s00_axi_awaddr				=> sCMB_axi_awaddr			,
			s00_axi_awprot				=> sCMB_axi_awprot			,
			s00_axi_awvalid				=> sCMB_axi_awvalid			,
			s00_axi_awready				=> sCMB_axi_awready			,
			s00_axi_wdata				=> sCMB_axi_wdata			,
			s00_axi_wstrb				=> sCMB_axi_wstrb			,
			s00_axi_wvalid				=> sCMB_axi_wvalid			,
			s00_axi_wready				=> sCMB_axi_wready			,
			s00_axi_bresp				=> sCMB_axi_bresp			,
			s00_axi_bvalid				=> sCMB_axi_bvalid			,
			s00_axi_bready				=> sCMB_axi_bready			,
			s00_axi_araddr				=> sCMB_axi_araddr			,
			s00_axi_arprot				=> sCMB_axi_arprot			,
			s00_axi_arvalid				=> sCMB_axi_arvalid			,
			s00_axi_arready				=> sCMB_axi_arready			,
			s00_axi_rdata				=> sCMB_axi_rdata			,
			s00_axi_rresp				=> sCMB_axi_rresp			,
			s00_axi_rvalid				=> sCMB_axi_rvalid			,
			s00_axi_rready				=> sCMB_axi_rready			,

			main_stat					=> main_stat                ,
			main_ctrl					=> main_ctrl                ,
			hw_ver         				=> hw_ver					,
			build_num					=> build_num			    ,
			peri_ctrl					=> peri_ctrl				,			
			mif_ctrl1					=> mif_ctrl1			    ,
			mif_ctrl2					=> mif_ctrl2			    ,
			mif_stat					=> mif_stat			    	,
		    ldma_ctrl                	=> ldma_ctrl             	,
			gdma_ctrl                	=> gdma_ctrl             	,
			list_end					=> list_end					,
			timeout_limit		        => timeout_limit            ,
		    fsm_stat                    => fsm_stat                 ,
			chksum1                     => chksum1                  ,
			chksum2                     => chksum2                  ,
		    gzl_coeff		        	=> gzl_coeff             	,
		    rd_stb                      => rd_stb                   ,
		    r1L                         => r1L                      ,
		    r1H                         => r1H                      ,
		    r2L                         => r2L                      ,
		    r2H                         => r2H                      ,
		    r3L                         => r3L                      ,
		    r3H                         => r3H                      ,
		    gzl1_stat				    => gzl1_stat                ,
		    gzl2_stat				    => gzl2_stat                ,
		    gzl3_stat				    => gzl3_stat                ,		    
			d_capt_stat					=> d_capt_stat				,
			d_capt_ctrl1				=> d_capt_ctrl1				,
			d_capt_ctrl2				=> d_capt_ctrl2             ,
			tvg_ctrl                    => tvg_ctrl                 ,
			dbg_ctrl                    => dbg_ctrl
		);

	-- main status
	main_stat(3 downto 0)       <= (others => '0');
	main_stat(5 downto 4)		<= fs2_sdo & fs1_sdo;
    main_stat(31 downto 6)      <= (others => '0');
	
	-- main control
	pl_master_rst				<= main_ctrl(0);
	reset_stat					<= main_ctrl(1);
	cdc_reset					<= main_ctrl(2);
	lm_reset					<= main_ctrl(3);
	win_bypass                  <= main_ctrl(4);
	rd_mode                     <= main_ctrl(5);
	
	afe_rst_n                   <= not main_ctrl(6);     -- active low reset
	
	lm_stt						<= main_ctrl(7);
	ifbw(2 downto 0)			<= main_ctrl(10 downto 8);
	sel(5 downto 0)             <= main_ctrl(21 downto 16);

	fs1_ctrl_sel                <= main_ctrl(24);
	fs2_ctrl_sel                <= main_ctrl(25);   
	
	-- List Mode Table DMA control
	ldma1_set_done				<= ldma_ctrl(16);
	ldma2_set_done				<= ldma_ctrl(17);
	ldma_length					<= ldma_ctrl(15 downto 0);
	wrtbl1						<= ldma_ctrl(20);
	wrtbl2						<= ldma_ctrl(21);

    -- Goertzel result DMA control
	gdma1_set_done				<= gdma_ctrl(16);
	gdma2_set_done				<= gdma_ctrl(17);
	gdma3_set_done				<= gdma_ctrl(18);
	gdma_length					<= gdma_ctrl(15 downto 0);
	

	--============================================================
	-- VNA Lite top module 
	--============================================================
	reset <= (not reset_n) or pl_master_rst;
	
	U_vna_accl : entity work.vna_accl
		port map(
			clk							=> clk						,
			aclk                        => aclk                     ,
			reset						=> reset					,
			cdc_reset					=> cdc_reset				,
			lm_reset					=> lm_reset					,
			win_bypass                  => win_bypass               ,
			lm_stt						=> lm_stt					,
			sel 				        => sel                      ,
			list_end					=> list_end					,
			timeout_limit				=> timeout_limit			,
			fsm_stat					=> fsm_stat					,
			chksum1						=> chksum1					,
			chksum2						=> chksum2					,
			gzl_coeff					=> gzl_coeff				,
			ifbw						=> ifbw						,
			mif_ctrl1					=> mif_ctrl1				,
			mif_ctrl2					=> mif_ctrl2				,
			mif_stat					=> mif_stat					,
			rd_mode                     => rd_mode                  ,
		    rd_stb                      => rd_stb_redge             ,
		    rd1L                        => r1L                      ,
		    rd1H                        => r1H                      ,
		    rd2L                        => r2L                      ,
		    rd2H                        => r2H                      ,
		    rd3L                        => r3L                      ,
		    rd3H                        => r3H                      ,
		    tvg_ctrl				    => tvg_ctrl                 ,			
			dbg_ctrl				    => dbg_ctrl                 ,
			fs1_sck             		=> fs1_sck					,
			fs1_sdi             		=> fs1_sdi					,
			fs1_sen             		=> fs1_sen					,
			fs1_sdo						=> fs1_sdo					,
			fs1_att_ctrl				=> fs1_att_ctrl				,
			fs2_sck             		=> fs2_sck					,
			fs2_sdi             		=> fs2_sdi					,
			fs2_sen             		=> fs2_sen					,
			fs2_sdo						=> fs2_sdo					,
			fs2_att_ctrl				=> fs2_att_ctrl				,
			adclk1						=> adclk1					,
			adclk2						=> adclk2					,
			adclk3						=> adclk3					,
			adclk4						=> adclk4					,
			ad1							=> ad1						,
			ad2							=> ad2						,
			ad3							=> ad3						,
			ad4							=> ad4						,
			ddr_ui_clk					=> ddr_ui_clk				,
			ddr_ui_clk_sync_rst			=> ddr_ui_clk_sync_rst		,
			ddr_init_cal_done       	=> ddr_init_cal_done       	,
			ddr_app_addr            	=> ddr_app_addr            	,
			ddr_app_cmd             	=> ddr_app_cmd             	,
			ddr_app_en              	=> ddr_app_en              	,
			ddr_app_wdf_data        	=> ddr_app_wdf_data        	,
			ddr_app_wdf_mask        	=> ddr_app_wdf_mask        	,
			ddr_app_wdf_end         	=> ddr_app_wdf_end         	,
			ddr_app_wdf_wren        	=> ddr_app_wdf_wren        	,
			ddr_app_rd_data         	=> ddr_app_rd_data         	,
			ddr_app_rd_data_end     	=> ddr_app_rd_data_end     	,
			ddr_app_rd_data_valid   	=> ddr_app_rd_data_valid   	,
			ddr_app_rdy             	=> ddr_app_rdy             	,
			ddr_app_wdf_rdy         	=> ddr_app_wdf_rdy         	,
			ddr_addn_ui_clkout1			=> ddr_addn_ui_clkout1		,
			ddr_addn_ui_clkout2			=> ddr_addn_ui_clkout2		,
			ddr_addn_ui_clkout3			=> ddr_addn_ui_clkout3		,
			wrtbl1						=> wrtbl1					,
			wrtbl2						=> wrtbl2					,
			ldma1_set_done      		=> ldma1_set_done      		,
			ldma2_set_done      		=> ldma2_set_done      		,
			ldma_length         		=> ldma_length         		,
			ldma1_tready      			=> ldma1_tready      		,
			ldma1_tvalid				=> ldma1_tvalid				,
			ldma1_tlast					=> ldma1_tlast				,
			ldma1_tkeep					=> ldma1_tkeep				,
			ldma1_tdata					=> ldma1_tdata				,
			ldma2_tready      			=> ldma2_tready      		,
			ldma2_tvalid				=> ldma2_tvalid				,
			ldma2_tlast					=> ldma2_tlast				,
			ldma2_tkeep					=> ldma2_tkeep				,
			ldma2_tdata					=> ldma2_tdata				,
			gdma1_set_done				=> gdma1_set_done			,
			gdma1_length				=> gdma_length				,
			gdma2_set_done				=> gdma2_set_done			,
			gdma2_length				=> gdma_length				,
			gdma3_set_done				=> gdma3_set_done			,
			gdma3_length				=> gdma_length				,
			gzl1_stat				    => gzl1_stat                ,
			gdma1_tready      			=> gdma1_tready      		,
			gdma1_tvalid				=> gdma1_tvalid				,
			gdma1_tlast					=> gdma1_tlast				,
			gdma1_tkeep					=> gdma1_tkeep				,
			gdma1_tdata					=> gdma1_tdata				,
			gzl2_stat				    => gzl2_stat                ,
			gdma2_tready      			=> gdma2_tready      		,
			gdma2_tvalid				=> gdma2_tvalid				,
			gdma2_tlast					=> gdma2_tlast				,
			gdma2_tkeep					=> gdma2_tkeep				,
			gdma2_tdata					=> gdma2_tdata				,
			gzl3_stat				    => gzl3_stat                ,
			gdma3_tready      			=> gdma3_tready      		,
			gdma3_tvalid				=> gdma3_tvalid				,
			gdma3_tlast					=> gdma3_tlast				,
			gdma3_tkeep					=> gdma3_tkeep				,
			gdma3_tdata					=> gdma3_tdata				,
            tdma_tready      			=> tdma_tready              ,
            tdma_tvalid				    => tdma_tvalid              , 
            tdma_tlast					=> tdma_tlast               , 
            tdma_tkeep					=> tdma_tkeep               , 
            tdma_tdata					=> tdma_tdata			    ,
			------------------------------------------
			-- raw data capture interface
			------------------------------------------
			cdma_sel					=> cdma_sel					, 
			cdma_set_done				=> cdma_set_done			,
			cdma_stt_pos				=> cdma_stt_pos				,
			capt_start               	=> capt_start				,
			capt_stb                 	=> capt_stb					,
			capt_data                	=> capt_data
        );	
		
		
    process(aclk)
    begin
        if rising_edge(aclk) then
            rd_stb_p1     <= rd_stb;
            rd_stb_p2     <= rd_stb_p1;
            rd_stb_redge  <= rd_stb_p1 and (not rd_stb_p2) and rd_mode;
        end if;
    
    end process;		

--	--============================================================
--	-- direct caputure test 
--	--============================================================
--	d_capt_rst                  <= d_capt_ctrl1(0);
--	d_dma_set_done				<= d_capt_ctrl1(1);
--	d_dma_length(31 downto 0)	<= d_capt_ctrl2(31 downto 0);
--	d_capt_stat(15)				<= d_dma_ready;
--	d_capt_stat(13 downto 0)	<= d_buf_fullness(13 downto 0);
--
--	U_d_capt_test : entity work.d_capt_test
--		port map(
--			clk							=> pl_clk1					,
--			aclk						=> aclk						,
--			reset						=> reset					,
--			test_rst					=> d_capt_rst				,
--			s_axis_tready       		=> d_capt_tready			,
--			s_axis_tvalid				=> d_capt_tvalid			,
--			s_axis_tlast				=> d_capt_tlast				,
--			s_axis_tkeep				=> d_capt_tkeep				,
--			s_axis_tdata				=> d_capt_tdata				,
--			dma_set_done				=> d_dma_set_done			,
--			dma_length					=> d_dma_length				,
--			dma_ready					=> d_dma_ready				,
--			buf_fullness            	=> d_buf_fullness
--		);	
		
	--============================================================
	-- direct caputure control 
	--============================================================
	cdma_rst                  	<= d_capt_ctrl1(0);
	cdma_set_done				<= d_capt_ctrl1(1);
	cdma_sel					<= d_capt_ctrl1(2);
	cdma_stt_pos				<= d_capt_ctrl1(19 downto 8);
	cdma_length(31 downto 0)	<= d_capt_ctrl2(31 downto 0);
	d_capt_stat(13 downto 0)	<= cdma_fullness(13 downto 0);

	U_d_capt_ctrl : entity work.d_capt_ctrl
		port map(
			clk							=> clk						,
			aclk						=> aclk						,
			reset						=> reset					,
			capt_rst					=> cdma_rst					,
			capt_stb                    => capt_stb                 ,
			capt_data                   => capt_data                , 
			s_axis_tready       		=> d_capt_tready			,
			s_axis_tvalid				=> d_capt_tvalid			,
			s_axis_tlast				=> d_capt_tlast				,
			s_axis_tkeep				=> d_capt_tkeep				,
			s_axis_tdata				=> d_capt_tdata				,
			dma_set_done				=> capt_start				,
			dma_length					=> cdma_length				,
			buf_fullness            	=> cdma_fullness
		);			
	
--	tpout(0)	<= d_dma_set_done;
--	tpout(1)	<= aclk;
--	tpout(2)	<= d_dma_ready;
--	tpout(3)	<= pl_clk1;
	
	tpout(0) <= fsm_stat(0);   -- complt_listtbl
	tpout(1) <= aclk;
	tpout(2) <= capt_start;
	tpout(3) <= clk;	
	
--	-----------------------------------------------------------
--	--  debug ila
--	-----------------------------------------------------------
--    U_dbg_vna_core_ila_0 :  dbg_vna_core_ila_0
--        port map(
--            clk                         => aclk,
--            probe0                      => rd_mode,  
--            probe1                      => rd_stb_redge, 
--            probe2                      => r1L, 
--            probe3                      => r1H
--        );
	
	
end arch;
