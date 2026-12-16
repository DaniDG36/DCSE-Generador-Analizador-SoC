----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.11.2026 17:47:27
-- Design Name: 
-- Module Name: Frecuenciometro_ADC - Behavioral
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

entity Frecuencimetro_ADC is
    Generic (
        H : integer := 100;
        OFFSET_ADC : integer := 2048
    );
    Port (
        CLK200 : in STD_LOGIC;
        nRST   : in STD_LOGIC;
        DRDY   : in STD_LOGIC;

        DATA_IN : in STD_LOGIC_VECTOR(11 downto 0);

        PERIODO : out STD_LOGIC_VECTOR(31 downto 0);
        VALID   : out STD_LOGIC
    );
end Frecuencimetro_ADC;

architecture Behavioral of Frecuencimetro_ADC is

    -- Umbrales del comparador con histéresis
    constant UMBRAL_ALTO : integer := OFFSET_ADC + H;
    constant UMBRAL_BAJO : integer := OFFSET_ADC - H;

    -- Dato recibido del ADC
    signal dato : integer range 0 to 4095;

    -- Estado del comparador
    signal estado_comp : STD_LOGIC := '0';

    -- Indica si ya se ha detectado el primer flanco
    signal primera_subida : STD_LOGIC := '0';

    -- Contador de muestras entre flancos ascendentes
    signal contador : unsigned(31 downto 0) := (others => '0');

begin

    -- Convertimos el dato del ADC a entero
    dato <= to_integer(unsigned(DATA_IN));

    -- Medida del periodo de la señal
    P_FREQ: Process (nRST, CLK200)
    begin

        if nRST = '0' then

            estado_comp <= '0';
            primera_subida <= '0';
            contador <= (others => '0');
            PERIODO <= (others => '0');
            VALID <= '0';

        elsif CLK200'event and CLK200 = '1' then

            VALID <= '0';

            if DRDY = '1' then

                -- Detectamos el flanco ascendente
                if estado_comp = '0' then

                    if dato > UMBRAL_ALTO then

                        estado_comp <= '1';

                        -- Esperamos al segundo flanco ascendente
                        if primera_subida = '1' then

                            PERIODO <= std_logic_vector(
                                contador + to_unsigned(1, 32)
                            );

                            VALID <= '1';

                        else

                            primera_subida <= '1';

                        end if;

                        contador <= (others => '0');

                    elsif primera_subida = '1' then

                        contador <= contador + 1;

                    end if;

                else

                    -- Detectamos el flanco descendente
                    if dato < UMBRAL_BAJO then
                        estado_comp <= '0';
                    end if;

                    if primera_subida = '1' then
                        contador <= contador + 1;
                    end if;

                end if;

            end if;

        end if;

    end process;

end Behavioral;
