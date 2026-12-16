----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.11.2026 17:55:03
-- Design Name: 
-- Module Name: tb_Frecuenciometro_ADC - Behavioral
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

entity tb_Frecuenciometro_ADC is
--  Port ( );
end tb_Frecuenciometro_ADC;

architecture Behavioral of tb_Frecuenciometro_ADC is

    component Frecuencimetro_ADC is
        Generic (
            H : integer := 100;
            OFFSET_ADC : integer := 2048
        );
        Port (
            CLK200  : in STD_LOGIC;
            nRST    : in STD_LOGIC;
            DRDY    : in STD_LOGIC;
            DATA_IN : in STD_LOGIC_VECTOR(11 downto 0);
            PERIODO : out STD_LOGIC_VECTOR(31 downto 0);
            VALID   : out STD_LOGIC
        );
    end component;

    signal CLK200  : STD_LOGIC := '0';
    signal nRST    : STD_LOGIC := '0';
    signal DRDY    : STD_LOGIC := '0';

    signal DATA_IN : STD_LOGIC_VECTOR(11 downto 0)
                    := (others => '0');

    signal PERIODO : STD_LOGIC_VECTOR(31 downto 0);
    signal VALID   : STD_LOGIC;

    constant clk_period : time := 5 ns;

    -- Secuencia de 16 muestras
    type tipo_muestras is array (0 to 15) of integer;

    constant muestras : tipo_muestras := (
        2300, 2300, 2048, 1800,
        1800, 1800, 2048, 1800,
        1800, 1800, 1800, 1800,
        1800, 1800, 1800, 1800
    );

begin

    UUT: Frecuencimetro_ADC
    port map (
        CLK200  => CLK200,
        nRST    => nRST,
        DRDY    => DRDY,
        DATA_IN => DATA_IN,
        PERIODO => PERIODO,
        VALID   => VALID
    );

    -- Generamos el reloj de 200 MHz
    process
    begin
        CLK200 <= '0';
        wait for clk_period/2;
        CLK200 <= '1';
        wait for clk_period/2;
    end process;

    -- Probamos la medida del periodo
    P_ESTIMULOS: process
    begin

        -- Reset inicial
        nRST <= '0';
        DRDY <= '0';
        DATA_IN <= (others => '0');

        wait for 100 ns;

        -- Quitamos el reset sincronizados con el reloj
        wait until falling_edge(CLK200);
        nRST <= '1';

        -- Enviamos 48 muestras (3 periodos)
        for i in 0 to 47 loop

            wait until falling_edge(CLK200);

            DATA_IN <= std_logic_vector(
                to_unsigned(muestras(i mod 16), 12)
            );

            DRDY <= '1';

            wait until falling_edge(CLK200);

            DRDY <= '0';

        end loop;

        wait;

    end process;

end Behavioral;
