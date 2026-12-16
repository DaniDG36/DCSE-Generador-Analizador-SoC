----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 16:08:04
-- Design Name: 
-- Module Name: Prescaler_TB - Behavioral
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

entity Prescaler_TB is
--  Port ( );
end Prescaler_TB;

architecture Behavioral of Prescaler_TB is

    component Prescaler is
        Port (
            CLK100 : in STD_LOGIC;
            nRST   : in STD_LOGIC;
            clkDiv : out STD_LOGIC
        );
    end component;

    signal CLK100 : STD_LOGIC := '0';
    signal nRST   : STD_LOGIC := '0';
    signal clkDiv : STD_LOGIC;

    constant clk_period : time := 10 ns;

begin

    UUT: Prescaler
    port map (
        CLK100 => CLK100,
        nRST   => nRST,
        clkDiv => clkDiv
    );

    -- generamos el reloj de 100 MHz
    process
    begin
        CLK100 <= '0';
        wait for clk_period/2;
        CLK100 <= '1';
        wait for clk_period/2;
    end process;

    -- comprobamos el prescaler y el reset
    process
    begin

        -- empezamos con el reset activado
        nRST <= '0';
        wait for 20 ns;

        --quitamos el reset y dejamos contar
        nRST <= '1';
        wait for 450 ns;

        --volvemos a activar el reset
        nRST <= '0';
        wait for 20 ns;

        --lo quitamos para ver si vuelve a contar bien
        nRST <= '1';
        wait for 300 ns;

        wait;

    end process;

end Behavioral;
