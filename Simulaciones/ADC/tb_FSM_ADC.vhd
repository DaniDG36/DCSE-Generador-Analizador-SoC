----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10.11.2026 18:18:09
-- Design Name: 
-- Module Name: tb_FSM_ADC - Behavioral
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

entity tb_FSM_ADC is
--  Port ( );
end tb_FSM_ADC;

architecture Behavioral of tb_FSM_ADC is

    signal CLK200 : STD_LOGIC := '0';
    signal clkDiv : STD_LOGIC := '0';
    signal nRST   : STD_LOGIC := '0';
    signal START  : STD_LOGIC := '0';

    signal D0 : STD_LOGIC := '1';
    signal D1 : STD_LOGIC := '0';

    signal CS   : STD_LOGIC;
    signal DRDY : STD_LOGIC;
    signal SCLK : STD_LOGIC;

    signal DATA0 : STD_LOGIC_VECTOR(11 downto 0);
    signal DATA1 : STD_LOGIC_VECTOR(11 downto 0);

    component FSM_ADC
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

    UUT: FSM_ADC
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


    -- Reloj principal de 200 MHz
    P_CLK200: process
    begin
        CLK200 <= '0';
        wait for 2.5 ns;
        CLK200 <= '1';
        wait for 2.5 ns;
    end process;


    -- Reloj dividido de 20 MHz
    P_CLKDIV: process
    begin
        clkDiv <= '0';
        wait for 25 ns;
        clkDiv <= '1';
        wait for 25 ns;
    end process;


    -- Reset e inicio de la adquisicion
    P_ESTIMULOS: process
    begin

        nRST <= '0';
        START <= '0';

        wait for 100 ns;

        nRST <= '1';

        wait for 100 ns;

        START <= '1';

        wait for 5 ns;

        START <= '0';

        wait;

    end process;

end Behavioral;
