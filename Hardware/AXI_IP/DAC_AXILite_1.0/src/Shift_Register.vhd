----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 15:53:44
-- Design Name: 
-- Module Name: Shift_Register - Behavioral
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

entity Shift_Register is
    Port (
        clkDiv   : in STD_LOGIC;
        DATA1    : in STD_LOGIC_VECTOR(11 downto 0);
        LoadData : in STD_LOGIC;
        enShift  : in STD_LOGIC;
        D1       : out STD_LOGIC
    );
end Shift_Register;

architecture Behavioral of Shift_Register is

    -- registro de 16 bits, empieza todo a 0
    signal registro : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');

begin

    process(clkDiv)
    begin
        if rising_edge(clkDiv) then

            --cargamos los 12 bits con los 4 ceros iniciales
            if LoadData = '1' then
                registro <= "0000" & DATA1;

            --si esta habilitado vamos desplazando los bits
            elsif enShift = '1' then
                registro <= registro(14 downto 0) & '0';

            end if;
        end if;
    end process;

    -- Enviamos el bit mas significativo al DAC
    D1 <= registro(15);
end Behavioral;