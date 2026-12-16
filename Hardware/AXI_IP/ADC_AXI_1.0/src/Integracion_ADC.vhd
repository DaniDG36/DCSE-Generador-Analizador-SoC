----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.11.2026 16:11:49
-- Design Name: 
-- Module Name: Integracion_ADC - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Integracion_ADC is
    Port (
        CLK200 : in STD_LOGIC;
        nRST   : in STD_LOGIC;
        START  : in STD_LOGIC;

        D0 : in STD_LOGIC;
        D1 : in STD_LOGIC;

        CS   : out STD_LOGIC;
        SCLK : out STD_LOGIC;
        DRDY : out STD_LOGIC;

        DATA0 : out STD_LOGIC_VECTOR(11 downto 0);
        DATA1 : out STD_LOGIC_VECTOR(11 downto 0);

        MAV       : out STD_LOGIC_VECTOR(11 downto 0);
        MAV_VALID : out STD_LOGIC;

        PERIODO       : out STD_LOGIC_VECTOR(31 downto 0);
        PERIODO_VALID : out STD_LOGIC
    );
end Integracion_ADC;

architecture Behavioral of Integracion_ADC is

    --señales para conectar los modulos
    signal DATA0_sig : STD_LOGIC_VECTOR(11 downto 0);
    signal DATA1_sig : STD_LOGIC_VECTOR(11 downto 0);
    signal DRDY_sig  : STD_LOGIC;

    component ADC_Controller is
        Port (
            CLK200 : in STD_LOGIC;
            nRST   : in STD_LOGIC;
            START  : in STD_LOGIC;

            D0 : in STD_LOGIC;
            D1 : in STD_LOGIC;

            CS   : out STD_LOGIC;
            DRDY : out STD_LOGIC;
            SCLK : out STD_LOGIC;

            DATA0 : out STD_LOGIC_VECTOR(11 downto 0);
            DATA1 : out STD_LOGIC_VECTOR(11 downto 0)
        );
    end component;

    component MAV_ADC is
        Port (
            CLK200  : in STD_LOGIC;
            nRST    : in STD_LOGIC;
            DRDY    : in STD_LOGIC;
            DATA_IN : in STD_LOGIC_VECTOR(11 downto 0);

            MAV   : out STD_LOGIC_VECTOR(11 downto 0);
            VALID : out STD_LOGIC
        );
    end component;

    component Frecuencimetro_ADC is
        Generic (
            H : integer := 100;
            OFFSET_ADC : integer := 2048
        );
        Port (
            CLK200  : in STD_LOGIC;
            nRST    : in STD_LOGIC;
            DRDY    : in STD_LOGIC;
            DATA_IN : in STD_LOGIC_VECTOR(11 downto 0);

            PERIODO : out STD_LOGIC_VECTOR(31 downto 0);
            VALID   : out STD_LOGIC
        );
    end component;

begin
    U1: ADC_Controller
    port map (
        CLK200 => CLK200,
        nRST   => nRST,
        START  => START,

        D0 => D0,
        D1 => D1,

        CS   => CS,
        DRDY => DRDY_sig,
        SCLK => SCLK,

        DATA0 => DATA0_sig,
        DATA1 => DATA1_sig
    );

    --se conectan las señales de salida del controlador
    DRDY  <= DRDY_sig;
    DATA0 <= DATA0_sig;
    DATA1 <= DATA1_sig;

    U2: MAV_ADC
    port map (
        CLK200  => CLK200,
        nRST    => nRST,
        DRDY    => DRDY_sig,
        DATA_IN => DATA0_sig,

        MAV   => MAV,
        VALID => MAV_VALID
    );

    U3: Frecuencimetro_ADC
    port map (
        CLK200  => CLK200,
        nRST    => nRST,
        DRDY    => DRDY_sig,
        DATA_IN => DATA0_sig,

        PERIODO => PERIODO,
        VALID   => PERIODO_VALID
    );

end Behavioral;
