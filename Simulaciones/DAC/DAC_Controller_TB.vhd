----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 16:25:08
-- Design Name: 
-- Module Name: DAC_Controller_TB - Behavioral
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

entity DAC_Controller_TB is
--  Port ( );
end DAC_Controller_TB;

architecture Behavioral of DAC_Controller_TB is

    component DAC_Controller is
        Port (
            CLK100  : in STD_LOGIC;
            nRST    : in STD_LOGIC;
            START   : in STD_LOGIC;
            DATA1   : in STD_LOGIC_VECTOR(11 downto 0);
            DONE    : out STD_LOGIC;
            D1      : out STD_LOGIC;
            nSYNC   : out STD_LOGIC;
            CLK_OUT : out STD_LOGIC
        );
    end component;

    signal CLK100  : STD_LOGIC := '0';
    signal nRST    : STD_LOGIC := '0';
    signal START   : STD_LOGIC := '0';
    signal DATA1   : STD_LOGIC_VECTOR(11 downto 0)
                     := (others => '0');

    signal DONE    : STD_LOGIC;
    signal D1      : STD_LOGIC;
    signal nSYNC   : STD_LOGIC;
    signal CLK_OUT : STD_LOGIC;

    constant clk_period : time := 10 ns;

begin

    UUT: DAC_Controller
    port map (
        CLK100  => CLK100,
        nRST    => nRST,
        START   => START,
        DATA1   => DATA1,
        DONE    => DONE,
        D1      => D1,
        nSYNC   => nSYNC,
        CLK_OUT => CLK_OUT
    );

    -- Generamos el reloj de 100 MHz
    process
    begin
        CLK100 <= '0';
        wait for clk_period/2;
        CLK100 <= '1';
        wait for clk_period/2;
    end process;

    -- Probamos el envio de dos datos
    process
    begin

        -- Reset inicial
        nRST <= '0';
        START <= '0';
        DATA1 <= (others => '0');
        wait for 100 ns;

        nRST <= '1';
        wait for 200 ns;

        -- Cargamos el primer dato
        DATA1 <= "101011000011";
        START <= '1';
        wait for 200 ns;

        START <= '0';

        -- Esperamos a que termine de enviar los bits
        wait for 2000 ns;

        -- Probamos con otro dato
        DATA1 <= "111100001010";
        START <= '1';
        wait for 200 ns;

        START <= '0';

        -- Dejamos que termine la segunda transmision
        wait for 2000 ns;

        wait;

    end process;
end Behavioral;