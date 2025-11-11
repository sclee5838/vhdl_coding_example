-------------------------------------------------------------------------------
--
-- Filename			: 	vna_accl.vhd
-- Project			:	VNALite
-- Company			:	
-- Class			: 	
-- Date				: 	2025.01.10
-- Tool version		:	Vivado 2021.2
--
-------------------------------------------------------------------------------
Library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_signed.all;
use ieee.std_logic_arith.all;

entity vna_accl is
	port(
		clk						: in 	std_logic;	-- 120MHz 3xFs PL running clock
		aclk                    : in 	std_logic;  
		reset					: in	std_logic;	-- active high
		
		------------------------------------------	
		--  PL register control
		------------------------------------------		
		cdc_reset				: in	std_logic;
		lm_reset				: in	std_logic;	-- listmode reset
		win_bypass              : in    std_logic;
		lm_stt					: in	std_logic;	-- listmode start
		sel 				    : in	std_logic_vector(5 downto 0);
		list_end				: in	std_logic_vector(11 downto 0);
		timeout_limit			: in	std_logic_vector(31 downto 0);
		fsm_stat				: out	std_logic_vector(31 downto 0);	
		chksum1					: out	std_logic_vector(31 downto 0);
		chksum2					: out	std_logic_vector(31 downto 0);
		gzl_coeff				: in	std_logic_vector(31 downto 0);
		ifbw					: in	std_logic_vector(2 downto 0);
		mif_ctrl1				: in	std_logic_vector(31 downto 0);
		mif_ctrl2				: in	std_logic_vector(31 downto 0);
		mif_stat				: out	std_logic_vector(31 downto 0);
		rd_mode					: in	std_logic;		-- 0 : burst mode(DMA),  1 : single mode(register)
		rd_stb					: in 	std_logic;		
		rd1L					: out	std_logic_vector(31 downto 0);
		rd1H					: out	std_logic_vector(31 downto 0);
		rd2L					: out	std_logic_vector(31 downto 0);
		rd2H					: out	std_logic_vector(31 downto 0);
		rd3L					: out	std_logic_vector(31 downto 0);
		rd3H					: out	std_logic_vector(31 downto 0);

		tvg_ctrl				: in	std_logic_vector(31 downto 0);
		dbg_ctrl				: in	std_logic_vector(7 downto 0);
		------------------------------------------	
		--  Frequency Synthesizer SPI control
		------------------------------------------
        fs1_sck             	: out   std_logic;
        fs1_sdi             	: out   std_logic;
        fs1_sen             	: out   std_logic;
		fs1_sdo					: in	std_logic;
		fs1_att_ctrl			: out   std_logic_vector(5 downto 0);
  
        fs2_sck             	: out   std_logic;
        fs2_sdi             	: out   std_logic;
        fs2_sen             	: out   std_logic;
		fs2_sdo					: in	std_logic;
		fs2_att_ctrl			: out   std_logic_vector(5 downto 0);		
		
		------------------------------------------	
		--  AD input
		------------------------------------------			
		adclk1					: in	std_logic;
		adclk2					: in	std_logic;
		adclk3					: in	std_logic;
		adclk4					: in	std_logic;
		ad1						: in	std_logic_vector(15 downto 0);
		ad2						: in	std_logic_vector(15 downto 0);
		ad3						: in	std_logic_vector(15 downto 0);
		ad4						: in	std_logic_vector(15 downto 0);		
		
		------------------------------------------	
		--  DDR4 MIG interface
		------------------------------------------	
		ddr_ui_clk				: in	std_logic;
		ddr_ui_clk_sync_rst		: in	std_logic;		
		ddr_init_cal_done       : in	std_logic;
		ddr_app_addr            : out	std_logic_vector(27 downto 0);
		ddr_app_cmd             : out	std_logic_vector(2 downto 0);
		ddr_app_en              : out	std_logic;
		ddr_app_wdf_data        : out	std_logic_vector(127 downto 0);
		ddr_app_wdf_mask        : out	std_logic_vector(15 downto 0);
		ddr_app_wdf_end         : out	std_logic;
		ddr_app_wdf_wren        : out	std_logic;
		ddr_app_rd_data         : in	std_logic_vector(127 downto 0);
		ddr_app_rd_data_end     : in	std_logic;
		ddr_app_rd_data_valid   : in	std_logic;
		ddr_app_rdy             : in	std_logic;
		ddr_app_wdf_rdy         : in	std_logic;				
		ddr_addn_ui_clkout1		: in	std_logic;	-- 100MHz
		ddr_addn_ui_clkout2		: in	std_logic;	-- 100MHz
		ddr_addn_ui_clkout3		: in	std_logic;	-- 300MHz
		
		------------------------------------------ 
		-- List Mode Table DMA (ldma) interface
		------------------------------------------ 		
		wrtbl1					: in	std_logic;
		wrtbl2					: in	std_logic;
		ldma1_set_done      	: in	std_logic;
		ldma2_set_done      	: in	std_logic;
		ldma_length         	: in	std_logic_vector(15 downto 0);

		ldma1_tready      		: out	std_logic;
		ldma1_tvalid			: in	std_logic;
		ldma1_tlast				: in	std_logic;
		ldma1_tkeep				: in	std_logic_vector(3 downto 0);
		ldma1_tdata				: in	std_logic_vector(31 downto 0);
	
		ldma2_tready      		: out	std_logic;
		ldma2_tvalid			: in	std_logic;
		ldma2_tlast				: in	std_logic;
		ldma2_tkeep				: in	std_logic_vector(3 downto 0);
		ldma2_tdata				: in	std_logic_vector(31 downto 0);
		
		------------------------------------------ 
		-- Goertzel Result DMA (gdma) interface
		------------------------------------------		
		gdma1_set_done			: in	std_logic;
		gdma1_length			: in	std_logic_vector(15 downto 0);
		gdma2_set_done			: in	std_logic;
		gdma2_length			: in	std_logic_vector(15 downto 0);
		gdma3_set_done			: in	std_logic;
		gdma3_length			: in	std_logic_vector(15 downto 0);

		gzl1_stat				: out	std_logic_vector(15 downto 0);
		gdma1_tready      		: in	std_logic;
		gdma1_tvalid			: out	std_logic;
		gdma1_tlast				: out	std_logic;
		gdma1_tkeep				: out	std_logic_vector(7 downto 0);
		gdma1_tdata				: out	std_logic_vector(63 downto 0);

		gzl2_stat				: out	std_logic_vector(15 downto 0);
		gdma2_tready      		: in	std_logic;
		gdma2_tvalid			: out	std_logic;
		gdma2_tlast				: out	std_logic;
		gdma2_tkeep				: out	std_logic_vector(7 downto 0);
		gdma2_tdata				: out	std_logic_vector(63 downto 0);

		gzl3_stat				: out	std_logic_vector(15 downto 0);
		gdma3_tready      		: in	std_logic;
		gdma3_tvalid			: out	std_logic;
		gdma3_tlast				: out	std_logic;
		gdma3_tkeep				: out	std_logic_vector(7 downto 0);
		gdma3_tdata				: out	std_logic_vector(63 downto 0);
		
		------------------------------------------ 
		-- Test Vector using DDR Mode DMA (tdma) interface
		------------------------------------------ 		
		tdma_tready      		: out	std_logic;
		tdma_tvalid				: in	std_logic;
		tdma_tlast				: in	std_logic;
		tdma_tkeep				: in	std_logic_vector(7 downto 0);
		tdma_tdata				: in	std_logic_vector(63 downto 0);
		
		------------------------------------------
		-- raw data capture interface
		------------------------------------------
		cdma_sel				: in	std_logic;
		cdma_set_done			: in	std_logic;
		cdma_stt_pos			: in	std_logic_vector(11 downto 0);
		capt_start              : out   std_logic;
		capt_stb                : out   std_logic;
		capt_data               : out   std_logic_vector(63 downto 0)		
	);	
end vna_accl;

architecture arch of vna_accl is

	signal fsm_gzl_stt				: std_logic;
	signal fsm_gzl_en				: std_logic;
	signal gzl_done					: std_logic_vector(2 downto 0);
	signal gzl_save					: std_logic;
	
	signal att1_set					: std_logic;
	signal att1_data				: std_logic_vector(23 downto 0);
	signal att2_set					: std_logic;
	signal att2_data				: std_logic_vector(23 downto 0);
	
	signal tvg_reset				: std_logic;							-- Reset @ every List Mode point
	signal tvg_start                : std_logic;							-- Read Start @ every List Mode
	signal tvg_rden					: std_logic;
	signal tvg_rdstb                : std_logic;
	signal tvg_valid                : std_logic;							-- valid signal
	signal tvg_data                 : std_logic_vector(63 downto 0);		-- AD4, AD3, AD2, AD1(15:0)
	signal tvg_length_words         : std_logic_vector(27 downto 0); 		-- Read Length of each List Mode point
	signal tvg_start_addr			: std_logic_vector(27 downto 0);		-- Start address of each List Mode point
	
	signal capt_addr				: std_logic_vector(11 downto 0);
begin
	
	U_lm : entity work.lm
		port map(
		    clk                     => clk                      ,
			aclk					=> aclk						,
			reset					=> reset					,
			testmode                => dbg_ctrl(3)              , 
			lm_reset				=> lm_reset					,
			lm_stt					=> lm_stt					,
			fsm_gzl_stt				=> fsm_gzl_stt				,
			fsm_gzl_en				=> fsm_gzl_en				,	
			gzl_done				=> gzl_done					,
			gzl_save				=> gzl_save					,
			list_end				=> list_end					,
			timeout_limit			=> timeout_limit			,
			fsm_stat				=> fsm_stat					,
			chksum1					=> chksum1					,
			chksum2					=> chksum2					,
			fs1_sck             	=> fs1_sck					,
			fs1_sdi             	=> fs1_sdi					,
			fs1_sen             	=> fs1_sen					,
			fs1_sdo					=> fs1_sdo					,
			att1_set				=> att1_set					,
			att1_data				=> att1_data				,
			fs2_sck             	=> fs2_sck					,
			fs2_sdi             	=> fs2_sdi					,
			fs2_sen             	=> fs2_sen					,
			fs2_sdo					=> fs2_sdo					,
			att2_set				=> att2_set					,
			att2_data				=> att2_data				,
			wrtbl1					=> wrtbl1					,
			wrtbl2					=> wrtbl2					,
			dma1_set_done       	=> ldma1_set_done			,
			dma2_set_done       	=> ldma2_set_done			,
			dma_length          	=> ldma_length				,
			m_axis1_tready      	=> ldma1_tready				,
			m_axis1_tvalid			=> ldma1_tvalid				,
			m_axis1_tlast			=> ldma1_tlast				,
			m_axis1_tkeep			=> ldma1_tkeep				,
			m_axis1_tdata			=> ldma1_tdata				,
			m_axis2_tready      	=> ldma2_tready				,
			m_axis2_tvalid			=> ldma2_tvalid				,
			m_axis2_tlast			=> ldma2_tlast				,
			m_axis2_tkeep			=> ldma2_tkeep				,
			m_axis2_tdata			=> ldma2_tdata				,
			ifbw					=> ifbw						,
--			tvg_rdstb               => tvg_rdstb				,
			tvg_reset				=> tvg_reset				,
			tvg_start               => tvg_start   				,
--			tvg_rden				=> tvg_rden					,
			tvg_length_words        => tvg_length_words 		,
			tvg_start_addr			=> tvg_start_addr			,
			cdma_sel				=> cdma_sel					,
			cdma_set_done			=> cdma_set_done			,
			cdma_stt_pos			=> cdma_stt_pos				,
			capt_start				=> capt_start				,
			capt_addr				=> capt_addr
		);

	fs1_att_ctrl(5 downto 0) <= att1_set & att1_data(4 downto 0);
	fs2_att_ctrl(5 downto 0) <= att2_set & att2_data(4 downto 0);
	

	U_sp : entity work.sp
		port map(
			clk						=> clk						,
			aclk					=> aclk						,	-- Used only for GZL buffer DMA Read 
			reset					=> reset					,
			testmode				=> dbg_ctrl(7 downto 0)		,
			cdc_reset				=> cdc_reset				,
			lm_reset				=> lm_reset					,
			win_bypass              => win_bypass               ,
			adclk1					=> adclk1					,
			adclk2					=> adclk2					,
			adclk3					=> adclk3					,
			adclk4					=> adclk4					,
			ad1						=> ad1						,
			ad2						=> ad2						,
			ad3						=> ad3						,
			ad4						=> ad4						,
			sel 				    => sel                      ,
			fsm_gzl_stt				=> fsm_gzl_stt				,
			ifbw					=> ifbw						,
			fsm_gzl_en				=> fsm_gzl_en				,
			gzl_coeff				=> gzl_coeff				,
			gzl_done 				=> gzl_done					,
			gzl_save				=> gzl_save					,
			s_axis1_tready      	=> gdma1_tready				,
			s_axis1_tvalid			=> gdma1_tvalid				,
			s_axis1_tlast			=> gdma1_tlast				,
			s_axis1_tkeep			=> gdma1_tkeep				,
			s_axis1_tdata			=> gdma1_tdata				,
			s_axis2_tready      	=> gdma2_tready				,
			s_axis2_tvalid			=> gdma2_tvalid				,
			s_axis2_tlast			=> gdma2_tlast				,
			s_axis2_tkeep			=> gdma2_tkeep				,
			s_axis2_tdata			=> gdma2_tdata				,
			s_axis3_tready      	=> gdma3_tready				,
			s_axis3_tvalid			=> gdma3_tvalid				,
			s_axis3_tlast			=> gdma3_tlast				,
			s_axis3_tkeep			=> gdma3_tkeep				,
			s_axis3_tdata			=> gdma3_tdata				,
			dma1_set_done			=> gdma1_set_done			,
			dma1_length				=> gdma1_length				,
			dma2_set_done			=> gdma2_set_done			,
			dma2_length				=> gdma2_length				,
			dma3_set_done			=> gdma3_set_done			,
			dma3_length				=> gdma3_length				,
			gzl1_stat          		=> gzl1_stat				,
			gzl2_stat          		=> gzl2_stat				,
			gzl3_stat          		=> gzl3_stat                ,
			rd_mode					=> rd_mode					,
			rd_stb					=> rd_stb					,
			rd1L					=> rd1L						,
			rd1H					=> rd1H						,
			rd2L					=> rd2L						,
			rd2H					=> rd2H						,
			rd3L					=> rd3L						,
			rd3H					=> rd3H						,
			tvb_stb_o				=> tvg_rdstb				,
			tvg_rden				=> tvg_rden					,
			tvg_ctrl				=> tvg_ctrl					,
			tvg_valid               => tvg_valid        		,
			tvg_data                => tvg_data                 ,
            -- raw data capture interface
			cdma_sel				=> cdma_sel					,
			capt_addr				=> capt_addr				,
            capt_stb                => capt_stb                 ,
            capt_data               => capt_data			
		);	


	U_mif : entity work.mif
		port map(
			clk						=> clk						,
			aclk					=> aclk			        	,	-- Used only for Tx DMA write
			reset					=> reset					,
			mif_ctrl1				=> mif_ctrl1				,
			mif_ctrl2				=> mif_ctrl2				,
			mif_stat				=> mif_stat					,
            tdma_tready      		=> tdma_tready              ,
            tdma_tvalid				=> tdma_tvalid              ,
            tdma_tlast				=> tdma_tlast               ,
            tdma_tkeep				=> tdma_tkeep               ,
            tdma_tdata				=> tdma_tdata				,
			tvg_reset				=> tvg_reset				,	-- test vector generator(tvg) reset
			tvg_start             	=> tvg_start        		,	-- test vector generator(tvg) start
			tvg_rden				=> tvg_rden					,
			tvg_rdstb               => tvg_rdstb        		,	-- test vector generator(tvg) read strobe
			tvg_valid               => tvg_valid        		,	-- test vector generator(tvg) data valid
			tvg_data                => tvg_data         		,	-- test vector generator(tvg) data
			tvg_length_words        => tvg_length_words 		,	-- test vector generator(tvg) lengths
			tvg_start_addr			=> tvg_start_addr			,	-- test vector generator(tvg) start address
			ddr_ui_clk				=> ddr_ui_clk				,
			ddr_ui_clk_sync_rst		=> ddr_ui_clk_sync_rst		,
			ddr_init_cal_done       => ddr_init_cal_done     	,
			ddr_app_addr            => ddr_app_addr          	,
			ddr_app_cmd             => ddr_app_cmd           	,
			ddr_app_en              => ddr_app_en            	,
			ddr_app_wdf_data        => ddr_app_wdf_data      	,
			ddr_app_wdf_mask        => ddr_app_wdf_mask      	,
			ddr_app_wdf_end         => ddr_app_wdf_end       	,
			ddr_app_wdf_wren        => ddr_app_wdf_wren      	,
			ddr_app_rd_data         => ddr_app_rd_data       	,
			ddr_app_rd_data_end     => ddr_app_rd_data_end   	,
			ddr_app_rd_data_valid   => ddr_app_rd_data_valid 	,
			ddr_app_rdy             => ddr_app_rdy           	,
			ddr_app_wdf_rdy         => ddr_app_wdf_rdy       	,
			ddr_addn_ui_clkout1		=> ddr_addn_ui_clkout1		,
			ddr_addn_ui_clkout2		=> ddr_addn_ui_clkout2		,
			ddr_addn_ui_clkout3		=> ddr_addn_ui_clkout3
		);


end arch;
