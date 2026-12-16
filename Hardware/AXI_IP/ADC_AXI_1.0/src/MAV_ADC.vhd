----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.11.2026 17:05:56
-- Design Name: 
-- Module Name: MAV_ADC - Behavioral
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

entity MAV_ADC is
    Port (
        CLK200  : in STD_LOGIC;
        nRST    : in STD_LOGIC;
        DRDY    : in STD_LOGIC;
        DATA_IN : in STD_LOGIC_VECTOR(11 downto 0);

        MAV     : out STD_LOGIC_VECTOR(11 downto 0);
        VALID   : out STD_LOGIC
    );
end MAV_ADC;

architecture Behavioral of MAV_ADC is
    signal acc : unsigned(27 downto 0) := (others => '0');
    signal cnt : unsigned(15 downto 0) := (others => '0');
    constant LAST_SAMPLE : unsigned(cnt'range) := (others => '1');
begin
    process(CLK200, nRST)
        variable bloque_sum : unsigned(acc'range);
    begin
        if nRST = '0' then
            acc <= (others => '0');
            cnt <= (others => '0');
            MAV <= (others => '0');
            VALID <= '0';
        elsif rising_edge(CLK200) then
            VALID <= '0';
            if DRDY = '1' then
                -- Los codigos del AD1 son no negativos: abs(x) = x.
                bloque_sum := acc + resize(unsigned(DATA_IN), acc'length);
                if cnt = LAST_SAMPLE then
                    MAV <= std_logic_vector(bloque_sum(27 downto 16));
                    VALID <= '1';
                    acc <= (others => '0');
                    cnt <= (others => '0');
                else
                    acc <= bloque_sum;
                    cnt <= cnt + 1;
                end if;
            end if;
        end if;
    end process;
end Behavioral;
