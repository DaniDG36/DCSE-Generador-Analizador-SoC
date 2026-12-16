----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 16:56:06
-- Design Name: 
-- Module Name: MemRAM_TB - Behavioral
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

entity MemRAM_TB is
--  Port ( );
end MemRAM_TB;

architecture Behavioral of MemRAM_TB is

    component MemRAM is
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
    end component;

    signal clk      : STD_LOGIC := '0';
    signal wr_ena   : STD_LOGIC := '0';
    signal addr_rd  : STD_LOGIC_VECTOR(13 downto 0) := (others => '0');
    signal addr_wr  : STD_LOGIC_VECTOR(13 downto 0) := (others => '0');
    signal data_in  : STD_LOGIC_VECTOR(11 downto 0) := (others => '0');
    signal data_out : STD_LOGIC_VECTOR(11 downto 0);

    constant clk_period : time := 10 ns;

begin

    UUT: MemRAM
    port map (
        clk      => clk,
        wr_ena   => wr_ena,
        addr_rd  => addr_rd,
        addr_wr  => addr_wr,
        data_in  => data_in,
        data_out => data_out
    );

    --generamos el reloj de 100 MHz
    process
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;

    --probamos las escrituras y lecturas de la RAM
    process
    begin

        --guardamos AC3 en la direccion 0
        wr_ena <= '1';
        addr_wr <= std_logic_vector(to_unsigned(0, 14));
        data_in <= x"AC3";
        wait for clk_period;

        --guardamos F0A en la direccion 1
        addr_wr <= std_logic_vector(to_unsigned(1, 14));
        data_in <= x"F0A";
        wait for clk_period;

        --scribimos en la ultima posicion
        addr_wr <= std_logic_vector(to_unsigned(16383, 14));
        data_in <= x"123";
        wait for clk_period;

        --desactivamos la escritura
        wr_ena <= '0';

        --leemos los datos que hemos guardado
        addr_rd <= std_logic_vector(to_unsigned(0, 14));
        wait for clk_period;

        addr_rd <= std_logic_vector(to_unsigned(1, 14));
        wait for clk_period;

        addr_rd <= std_logic_vector(to_unsigned(16383, 14));
        wait for clk_period;

        --intentamos escribir sin habilitar la RAM
        addr_wr <= std_logic_vector(to_unsigned(0, 14));
        data_in <= x"FFF";
        wait for clk_period;

        --comprobamos que sigue guardado AC3
        addr_rd <= std_logic_vector(to_unsigned(0, 14));
        wait for clk_period;

        wait;

    end process;

end Behavioral;
