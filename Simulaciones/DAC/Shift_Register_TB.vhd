----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 15:59:50
-- Design Name: 
-- Module Name: Shift_Register_TB - Behavioral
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

entity Shift_Register_TB is
--  Port ( );
end Shift_Register_TB;

architecture Behavioral of Shift_Register_TB is

    component Shift_Register is
        Port (
            clkDiv   : in STD_LOGIC;
            DATA1    : in STD_LOGIC_VECTOR(11 downto 0);
            LoadData : in STD_LOGIC;
            enShift  : in STD_LOGIC;
            D1       : out STD_LOGIC
        );
    end component;

    signal clkDiv   : STD_LOGIC := '0';
    signal DATA1    : STD_LOGIC_VECTOR(11 downto 0) := (others => '0');
    signal LoadData : STD_LOGIC := '0';
    signal enShift  : STD_LOGIC := '0';
    signal D1       : STD_LOGIC;

    constant clk_period : time := 100 ns;

begin

    UUT: Shift_Register
    port map (
        clkDiv   => clkDiv,
        DATA1    => DATA1,
        LoadData => LoadData,
        enShift  => enShift,
        D1       => D1
    );

    --reloj de 10 MHz
    process
    begin
        clkDiv <= '0';
        wait for clk_period/2;
        clkDiv <= '1';
        wait for clk_period/2;
    end process;

    -- Probamos la carga y el desplazamiento
    process
    begin

        --cargamos el primer dato
        DATA1 <= "101011000011";
        LoadData <= '1';
        wait for clk_period;

        --desplazamos los primeros 6 bits
        LoadData <= '0';
        enShift <= '1';
        wait for 6*clk_period;

        --paramos un momento el desplazamiento
        enShift <= '0';
        wait for 2*clk_period;

        --seguimos desplazando los 10 restantes
        enShift <= '1';
        wait for 10*clk_period;

        --segundo dato
        enShift <= '0';
        DATA1 <= "111100001010";
        LoadData <= '1';
        wait for clk_period;

        --volvemos a desplazar los bits
        LoadData <= '0';
        enShift <= '1';
        wait for 16*clk_period;

        -- fin
        enShift <= '0';
        wait;

    end process;

end Behavioral;
