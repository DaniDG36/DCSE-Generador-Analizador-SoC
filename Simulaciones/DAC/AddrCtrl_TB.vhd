----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 17:17:43
-- Design Name: 
-- Module Name: AddrCtrl_TB - Behavioral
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

entity AddrCtrl_TB is
--  Port ( );
end AddrCtrl_TB;

architecture Behavioral of AddrCtrl_TB is

    component AddrCtrl is
        Port (
            clk100  : in STD_LOGIC;
            nRST    : in STD_LOGIC;
            DONE    : in STD_LOGIC;
            addr_rd : out STD_LOGIC_VECTOR(13 downto 0);
            START   : out STD_LOGIC
        );
    end component;

    signal clk100  : STD_LOGIC := '0';
    signal nRST    : STD_LOGIC := '0';
    signal DONE    : STD_LOGIC := '1';
    signal addr_rd : STD_LOGIC_VECTOR(13 downto 0);
    signal START   : STD_LOGIC;

    constant clk_period : time := 10 ns;

begin

    UUT: AddrCtrl
    port map (
        clk100  => clk100,
        nRST    => nRST,
        DONE    => DONE,
        addr_rd => addr_rd,
        START   => START
    );

    --generamos el reloj de 100 MHz
    process
    begin
        clk100 <= '0';
        wait for clk_period/2;
        clk100 <= '1';
        wait for clk_period/2;
    end process;

    --probamos el contador de direcciones
    process
    begin

        --empezamos con el reset activado
        nRST <= '0';
        DONE <= '1';
        wait for 30 ns;

        nRST <= '1';
        wait for 40 ns;

        --simulamos el final de la primera transmision
        DONE <= '0';
        wait for 50 ns;
        DONE <= '1';
        wait for 60 ns;

        --segunda transmision
        DONE <= '0';
        wait for 50 ns;
        DONE <= '1';
        wait for 60 ns;

        --dejamos DONE a 1 para ver que no sigue contando
        wait for 100 ns;

        --tercera transmision
        DONE <= '0';
        wait for 50 ns;
        DONE <= '1';
        wait for 60 ns;

        --reiniciamos el contador
        nRST <= '0';
        wait for 30 ns;

        nRST <= '1';
        wait;

    end process;

end Behavioral;
