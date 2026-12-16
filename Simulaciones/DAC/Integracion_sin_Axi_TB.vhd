----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 17:52:03
-- Design Name: 
-- Module Name: Integracion_sin_Axi_TB - Behavioral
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

entity Integracion_sin_Axi_TB is
--  Port ( );
end Integracion_sin_Axi_TB;

architecture Behavioral of Integracion_sin_Axi_TB is

    component Integracion_sin_Axi is
        Port (
            CLK100  : in STD_LOGIC;
            nRST    : in STD_LOGIC;
            START_in : in STD_LOGIC;
            wr_ena  : in STD_LOGIC;
            addr_wr : in STD_LOGIC_VECTOR(13 downto 0);
            data_in : in STD_LOGIC_VECTOR(11 downto 0);
            D1      : out STD_LOGIC;
            nSYNC   : out STD_LOGIC;
            CLK_OUT : out STD_LOGIC
        );
    end component;

    signal CLK100   : STD_LOGIC := '0';
    signal nRST     : STD_LOGIC := '0';
    signal START_in : STD_LOGIC := '0';
    signal wr_ena   : STD_LOGIC := '0';
    signal addr_wr  : STD_LOGIC_VECTOR(13 downto 0)
                      := (others => '0');
    signal data_in  : STD_LOGIC_VECTOR(11 downto 0)
                      := (others => '0');

    signal D1      : STD_LOGIC;
    signal nSYNC   : STD_LOGIC;
    signal CLK_OUT : STD_LOGIC;

    constant clk_period : time := 10 ns;

begin

    UUT: Integracion_sin_Axi
    port map (
        CLK100   => CLK100,
        nRST     => nRST,
        START_in => START_in,
        wr_ena   => wr_ena,
        addr_wr  => addr_wr,
        data_in  => data_in,
        D1       => D1,
        nSYNC    => nSYNC,
        CLK_OUT  => CLK_OUT
    );

    --reloj de 100 MHz
    process
    begin
        CLK100 <= '0';
        wait for clk_period/2;
        CLK100 <= '1';
        wait for clk_period/2;
    end process;

    --cargamos los datos y probamos el DAC
    process
    begin

        --reset inicial
        nRST <= '0';
        START_in <= '0';
        wr_ena <= '0';
        wait for 100 ns;

        --escribimos el primer dato en la direccion 0
        wr_ena <= '1';
        addr_wr <= std_logic_vector(to_unsigned(0, 14));
        data_in <= x"AC3";
        wait for clk_period;

        --segundo dato en la direccion 1
        addr_wr <= std_logic_vector(to_unsigned(1, 14));
        data_in <= x"F0A";
        wait for clk_period;

        --tercer dato en la direccion 2
        addr_wr <= std_logic_vector(to_unsigned(2, 14));
        data_in <= x"123";
        wait for clk_period;

        --terminamos de escribir
        wr_ena <= '0';
        wait for 100 ns;

        --quitamos el reset
        nRST <= '1';
        wait for 200 ns;

        --iniciamos la primera transmision
        START_in <= '1';
        wait for 200 ns;
        START_in <= '0';

        --dejamos que se transmitan varios datos
        wait for 8000 ns;

        wait;

    end process;

end Behavioral;
