library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ADC_AXI_v1_0 is
	generic (
		-- Users to add parameters here
        
		-- User parameters ends
		-- Do not modify the parameters beyond this line


		-- Parameters of Axi Slave Bus Interface S00_AXI
		C_S00_AXI_DATA_WIDTH	: integer	:= 32;
		C_S00_AXI_ADDR_WIDTH	: integer	:= 4
	);
	port (
		-- Users to add ports here
        --señales del ADC
        CLK200 : in std_logic;--reloj de adquisicion a 200MHz
        nRST   : in std_logic;
        --entradas de datos del ADC
        D0 : in std_logic;
        D1 : in std_logic;
    
        --señales de control del ADC
        CS   : out std_logic;
        SCLK : out std_logic;
        DRDY : out std_logic;
		-- User ports ends
		-- Do not modify the ports beyond this line


		-- Ports of Axi Slave Bus Interface S00_AXI
		s00_axi_aclk	: in std_logic;
		s00_axi_aresetn	: in std_logic;
		s00_axi_awaddr	: in std_logic_vector(C_S00_AXI_ADDR_WIDTH-1 downto 0);
		s00_axi_awprot	: in std_logic_vector(2 downto 0);
		s00_axi_awvalid	: in std_logic;
		s00_axi_awready	: out std_logic;
		s00_axi_wdata	: in std_logic_vector(C_S00_AXI_DATA_WIDTH-1 downto 0);
		s00_axi_wstrb	: in std_logic_vector((C_S00_AXI_DATA_WIDTH/8)-1 downto 0);
		s00_axi_wvalid	: in std_logic;
		s00_axi_wready	: out std_logic;
		s00_axi_bresp	: out std_logic_vector(1 downto 0);
		s00_axi_bvalid	: out std_logic;
		s00_axi_bready	: in std_logic;
		s00_axi_araddr	: in std_logic_vector(C_S00_AXI_ADDR_WIDTH-1 downto 0);
		s00_axi_arprot	: in std_logic_vector(2 downto 0);
		s00_axi_arvalid	: in std_logic;
		s00_axi_arready	: out std_logic;
		s00_axi_rdata	: out std_logic_vector(C_S00_AXI_DATA_WIDTH-1 downto 0);
		s00_axi_rresp	: out std_logic_vector(1 downto 0);
		s00_axi_rvalid	: out std_logic;
		s00_axi_rready	: in std_logic
	);
end ADC_AXI_v1_0;

architecture arch_imp of ADC_AXI_v1_0 is

	-- component declaration
	component ADC_AXI_v1_0_S00_AXI is
		generic (
		C_S_AXI_DATA_WIDTH	: integer	:= 32;
		C_S_AXI_ADDR_WIDTH	: integer	:= 4
		);
		port (
		
        START_ADC : out std_logic;
        MAV_ADC     : in STD_LOGIC_VECTOR(11 downto 0);
        PERIODO_ADC : in STD_LOGIC_VECTOR(31 downto 0);
        DRDY_ADC  : in std_logic;

		S_AXI_ACLK	: in std_logic;
		S_AXI_ARESETN	: in std_logic;
		S_AXI_AWADDR	: in std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
		S_AXI_AWPROT	: in std_logic_vector(2 downto 0);
		S_AXI_AWVALID	: in std_logic;
		S_AXI_AWREADY	: out std_logic;
		S_AXI_WDATA	: in std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
		S_AXI_WSTRB	: in std_logic_vector((C_S_AXI_DATA_WIDTH/8)-1 downto 0);
		S_AXI_WVALID	: in std_logic;
		S_AXI_WREADY	: out std_logic;
		S_AXI_BRESP	: out std_logic_vector(1 downto 0);
		S_AXI_BVALID	: out std_logic;
		S_AXI_BREADY	: in std_logic;
		S_AXI_ARADDR	: in std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
		S_AXI_ARPROT	: in std_logic_vector(2 downto 0);
		S_AXI_ARVALID	: in std_logic;
		S_AXI_ARREADY	: out std_logic;
		S_AXI_RDATA	: out std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
		S_AXI_RRESP	: out std_logic_vector(1 downto 0);
		S_AXI_RVALID	: out std_logic;
		S_AXI_RREADY	: in std_logic
		);
	end component ADC_AXI_v1_0_S00_AXI;
   
    --señales para conectar los registros AXI con el controlador
    signal START_sig : STD_LOGIC;
    signal DATA0_sig : STD_LOGIC_VECTOR(11 downto 0);
    signal DATA1_sig : STD_LOGIC_VECTOR(11 downto 0);
    signal DRDY_sig  : STD_LOGIC;
    
    signal MAV_sig       : std_logic_vector(11 downto 0);
    signal MAV_VALID_sig : std_logic;

    signal PERIODO_sig       : std_logic_vector(31 downto 0);
    signal PERIODO_VALID_sig : std_logic;
    
component Integracion_ADC is
    Port (
        CLK200 : in STD_LOGIC;
        nRST   : in STD_LOGIC;
        START  : in STD_LOGIC;

        D0     : in STD_LOGIC;
        D1     : in STD_LOGIC;

        CS     : out STD_LOGIC;
        DRDY   : out STD_LOGIC;
        SCLK   : out STD_LOGIC;

        DATA0  : out STD_LOGIC_VECTOR(11 downto 0);
        DATA1  : out STD_LOGIC_VECTOR(11 downto 0);
        
        MAV       : out std_logic_vector(11 downto 0);
        MAV_VALID : out std_logic;

        PERIODO       : out std_logic_vector(31 downto 0);
        PERIODO_VALID : out std_logic
    );
end component;

    
begin

-- Instantiation of Axi Bus Interface S00_AXI
ADC_AXI_v1_0_S00_AXI_inst : ADC_AXI_v1_0_S00_AXI
	generic map (
		C_S_AXI_DATA_WIDTH	=> C_S00_AXI_DATA_WIDTH,
		C_S_AXI_ADDR_WIDTH	=> C_S00_AXI_ADDR_WIDTH
	)
	port map (
	    
        START_ADC => START_sig,
        MAV_ADC     => MAV_sig,
        PERIODO_ADC => PERIODO_sig,
        DRDY_ADC  => DRDY_sig,

	    
		S_AXI_ACLK	=> s00_axi_aclk,
		S_AXI_ARESETN	=> s00_axi_aresetn,
		S_AXI_AWADDR	=> s00_axi_awaddr,
		S_AXI_AWPROT	=> s00_axi_awprot,
		S_AXI_AWVALID	=> s00_axi_awvalid,
		S_AXI_AWREADY	=> s00_axi_awready,
		S_AXI_WDATA	=> s00_axi_wdata,
		S_AXI_WSTRB	=> s00_axi_wstrb,
		S_AXI_WVALID	=> s00_axi_wvalid,
		S_AXI_WREADY	=> s00_axi_wready,
		S_AXI_BRESP	=> s00_axi_bresp,
		S_AXI_BVALID	=> s00_axi_bvalid,
		S_AXI_BREADY	=> s00_axi_bready,
		S_AXI_ARADDR	=> s00_axi_araddr,
		S_AXI_ARPROT	=> s00_axi_arprot,
		S_AXI_ARVALID	=> s00_axi_arvalid,
		S_AXI_ARREADY	=> s00_axi_arready,
		S_AXI_RDATA	=> s00_axi_rdata,
		S_AXI_RRESP	=> s00_axi_rresp,
		S_AXI_RVALID	=> s00_axi_rvalid,
		S_AXI_RREADY	=> s00_axi_rready
	);

	-- Add user logic here
	
    --se conecta el controlador con los registros AXI
    U1: Integracion_ADC
        port map (
            CLK200 => CLK200,
            nRST   => nRST,
            START  => START_sig,

            D0 => D0,
            D1 => D1,

            CS   => CS,
            SCLK => SCLK,
            DRDY => DRDY_sig,

            DATA0 => DATA0_sig,
            DATA1 => DATA1_sig,

            MAV       => MAV_sig,
            MAV_VALID => MAV_VALID_sig,

            PERIODO       => PERIODO_sig,
            PERIODO_VALID => PERIODO_VALID_sig
        );
    
    DRDY <= DRDY_sig;
    
	-- User logic ends

end arch_imp;
