----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 25.11.2026 20:28:37
-- Design Name: 
-- Module Name: ADC_Controller - Behavioral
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

entity ADC_Controller is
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
        DATA1  : out STD_LOGIC_VECTOR(11 downto 0)
    );
end ADC_Controller;

architecture Behavioral of ADC_Controller is

    -- Senal para conectar los modulos
    signal clkDiv : STD_LOGIC;

    component Prescaler_ADC is
        Port (
            CLK200 : in STD_LOGIC;
            nRST   : in STD_LOGIC;
            clkDiv : out STD_LOGIC
        );
    end component;

    component FSM_ADC is
        Port (
            CLK200 : in STD_LOGIC;
            nRST   : in STD_LOGIC;
            START  : in STD_LOGIC;
            clkDiv : in STD_LOGIC;

            D0     : in STD_LOGIC;
            D1     : in STD_LOGIC;

            CS     : out STD_LOGIC;
            DRDY   : out STD_LOGIC;
            SCLK   : out STD_LOGIC;

            DATA0  : out STD_LOGIC_VECTOR(11 downto 0);
            DATA1  : out STD_LOGIC_VECTOR(11 downto 0)
        );
    end component;

begin

    U1: Prescaler_ADC
    port map (
        CLK200 => CLK200,
        nRST   => nRST,
        clkDiv => clkDiv
    );

    U2: FSM_ADC
    port map (
        CLK200 => CLK200,
        nRST   => nRST,
        START  => START,
        clkDiv => clkDiv,

        D0     => D0,
        D1     => D1,

        CS     => CS,
        DRDY   => DRDY,
        SCLK   => SCLK,

        DATA0  => DATA0,
        DATA1  => DATA1
    );

end Behavioral;
