----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 17:11:46
-- Design Name: 
-- Module Name: AddrCtrl - Behavioral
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

entity AddrCtrl is
    Port (
        clk100  : in STD_LOGIC;
        nRST    : in STD_LOGIC;
        DONE    : in STD_LOGIC;
        addr_rd : out STD_LOGIC_VECTOR(13 downto 0);
        START   : out STD_LOGIC
    );
end AddrCtrl;

architecture Behavioral of AddrCtrl is

    signal done_rg1, done_rg2 : STD_LOGIC;--biestables detflanco
    signal enCnt : STD_LOGIC;
    signal conta : unsigned(13 downto 0);--salida counter

begin
    --DetFlanco
    --detectamos el flanco de subida de DONE
    process(clk100, nRST)
    begin
        if nRST = '0' then
            done_rg1 <= '1';
            done_rg2 <= '1';

        elsif rising_edge(clk100) then
            done_rg1 <= DONE;
            done_rg2 <= done_rg1;
        end if;
    end process;

    enCnt <= done_rg1 and not done_rg2;

    --Counter
    --contador de direcciones
    process(clk100, nRST)
    begin
        if nRST = '0' then
            conta <= (others => '0');

        elsif rising_edge(clk100) then
            if enCnt = '1'then
                conta <= conta + 1;
            end if;
        end if;
    end process;

    --Register
    --mantenemos START hasta que el DAC comienza la transmision
    process(clk100, nRST)
    begin
        if nRST = '0' then
            START <= '0';

        elsif rising_edge(clk100) then
            if enCnt = '1'then
                START <= '1';
            elsif DONE = '0' then
                START <= '0';
            end if;
        end if;
    end process;

    addr_rd <= std_logic_vector(conta);

end Behavioral;
