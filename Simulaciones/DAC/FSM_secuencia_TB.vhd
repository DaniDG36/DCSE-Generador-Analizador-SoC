----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 15:41:10
-- Design Name: 
-- Module Name: FSM_secuencia_TB - Behavioral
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

entity FSM_secuencia_TB is
--  Port ( );
end FSM_secuencia_TB;

architecture Behavioral of FSM_secuencia_TB is

    component FSM_DAC is
        Port (
            clkDiv   : in STD_LOGIC;
            nRST     : in STD_LOGIC;
            START    : in STD_LOGIC;
            LoadData : out STD_LOGIC;
            enShift  : out STD_LOGIC;
            DONE     : out STD_LOGIC;
            nSYNC    : out STD_LOGIC
        );
    end component;

    signal clkDiv   : STD_LOGIC := '0';
    signal nRST     : STD_LOGIC := '0';
    signal START    : STD_LOGIC := '0';

    signal LoadData : STD_LOGIC;
    signal enShift  : STD_LOGIC;
    signal DONE     : STD_LOGIC;
    signal nSYNC    : STD_LOGIC;

    constant clk_period : time := 100 ns;

begin

    UUT: FSM_DAC
    port map (
        clkDiv   => clkDiv,
        nRST     => nRST,
        START    => START,
        LoadData => LoadData,
        enShift  => enShift,
        DONE     => DONE,
        nSYNC    => nSYNC
    );

    -- generamos el reloj de 10 MHz
    process
    begin
        clkDiv <= '0';
        wait for clk_period/2;
        clkDiv <= '1';
        wait for clk_period/2;
    end process;

    -- probamos los cambios de estado
    process
    begin

        -- reset inicial
        nRST <= '0';
        START <= '0';
        wait for 200 ns;

        nRST <= '1';
        wait for 200 ns;

        -- empezamos la primera transmision
        START <= '1';
        wait for 200 ns;

        START <= '0';

        -- dejamos que termine la transmision
        wait for 2000 ns;

        --mpezamos otra transmision
        START <= '1';
        wait for 200 ns;

        START <= '0';
        wait for 2000 ns;

        wait;

    end process;
    
end Behavioral;
