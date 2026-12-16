----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 16:53:41
-- Design Name: 
-- Module Name: MemRAM - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity MemRAM is
    generic (
        d_width : integer := 12;
        addr_width : integer := 14
    );
    Port (
        clk      : in STD_LOGIC;
        wr_ena   : in STD_LOGIC;
        addr_rd  : in STD_LOGIC_VECTOR(addr_width-1 downto 0);
        addr_wr  : in STD_LOGIC_VECTOR(addr_width-1 downto 0);
        data_in  : in STD_LOGIC_VECTOR(d_width-1 downto 0);
        data_out : out STD_LOGIC_VECTOR(d_width-1 downto 0)
    );
end MemRAM;

architecture Behavioral of MemRAM is

    --definimos la memoria con el tamaño indicado
    type memory is array (0 to (2**addr_width)-1)
                   of STD_LOGIC_VECTOR(d_width-1 downto 0);

    signal ram : memory;

begin

    --leemos y escribimos los datos en cada flanco de reloj
    process(clk)
    begin
        if rising_edge(clk) then

            --si esta habilitada la escritura guardamos el dato
            if wr_ena = '1' then
                ram(to_integer(unsigned(addr_wr))) <= data_in;
            end if;

            --leemos la direccion seleccionada
            data_out <= ram(to_integer(unsigned(addr_rd)));

        end if;
    end process;

end Behavioral;