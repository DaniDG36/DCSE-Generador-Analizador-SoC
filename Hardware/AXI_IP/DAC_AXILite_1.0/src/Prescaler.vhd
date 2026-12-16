----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 16:06:18
-- Design Name: 
-- Module Name: Prescaler - Behavioral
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

entity Prescaler is
    Port (
        CLK100 : in STD_LOGIC;
        nRST   : in STD_LOGIC;
        clkDiv : out STD_LOGIC
    );
end Prescaler;

architecture Behavioral of Prescaler is

    signal conta : integer range 0 to 4 := 0;
    signal clk_aux : STD_LOGIC := '0';

begin
    process(CLK100, nRST)
    begin
        if nRST = '0' then
            conta <= 0;
            clk_aux <= '0';

        elsif rising_edge(CLK100) then
            if conta = 4 then
                conta <= 0; 
                -- cada 5 ciclos cambiamos el valor del reloj
                clk_aux <= not clk_aux;
            else
                conta <= conta + 1;
            end if;
        end if;
    end process;
-- sacamos el relj dividido
    clkDiv <= clk_aux;

end Behavioral;
