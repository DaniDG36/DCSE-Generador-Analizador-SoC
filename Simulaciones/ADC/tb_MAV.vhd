----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date: 11.12.2026
-- Design Name: Practica Final DCSE
-- Module Name: tb_MAV - Behavioral
-- Project Name: Practica_Final
-- Target Devices: Zybo Z7-10
-- Tool Versions: Vivado 2019.2
-- Description: Banco de pruebas del MAV por bloques de 65536 muestras.
--
-- Dependencies: MAV_ADC.vhd
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_MAV is
end tb_MAV;

architecture Behavioral of tb_MAV is

    component MAV_ADC is
        Port (
            CLK200  : in STD_LOGIC;
            nRST    : in STD_LOGIC;
            DRDY    : in STD_LOGIC;
            DATA_IN : in STD_LOGIC_VECTOR(11 downto 0);
            MAV     : out STD_LOGIC_VECTOR(11 downto 0);
            VALID   : out STD_LOGIC
        );
    end component;

    signal CLK200  : STD_LOGIC := '0';
    signal nRST    : STD_LOGIC := '0';
    signal DRDY    : STD_LOGIC := '0';
    signal DATA_IN : STD_LOGIC_VECTOR(11 downto 0) := (others => '0');
    signal MAV     : STD_LOGIC_VECTOR(11 downto 0);
    signal VALID   : STD_LOGIC;

    constant clk_period     : time := 5 ns;
    constant CICLOS_DRDY    : integer := 200;
    constant MUESTRAS       : integer := 65536;

begin

    UUT: MAV_ADC
        port map (
            CLK200  => CLK200,
            nRST    => nRST,
            DRDY    => DRDY,
            DATA_IN => DATA_IN,
            MAV     => MAV,
            VALID   => VALID
        );

    -- Reloj de 200 MHz.
    P_CLK: process
    begin
        CLK200 <= '0';
        wait for clk_period/2;
        CLK200 <= '1';
        wait for clk_period/2;
    end process;

    P_ESTIMULOS: process
    begin
        -- Liberamos el reset antes de presentar la primera muestra.
        wait for 100 ns;
        nRST <= '1';

        for bloque in 1 to 5 loop

            -- Antes de la quinta prueba interrumpimos un bloque con un reset.
            if bloque = 5 then
                DATA_IN <= X"FFF";
                for i in 1 to 123 loop
                    for ciclo in 1 to CICLOS_DRDY-1 loop
                        wait until rising_edge(CLK200);
                    end loop;
                    DRDY <= '1';
                    wait until rising_edge(CLK200);
                    DRDY <= '0';
                end loop;

                wait until falling_edge(CLK200);
                nRST <= '0';
                wait for 100 ns;
                nRST <= '1';
            end if;

            for i in 1 to MUESTRAS loop
                -- Valores esperados por bloque: 2048, 0, 4095, 2047 y 2048.
                if bloque = 1 or bloque = 5 then
                    DATA_IN <= X"800";
                elsif bloque = 2 then
                    DATA_IN <= X"000";
                elsif bloque = 3 then
                    DATA_IN <= X"FFF";
                elsif i mod 2 = 0 then
                    DATA_IN <= X"FFF";
                else
                    DATA_IN <= X"000";
                end if;

                -- Dejamos pasar un periodo de muestra con DRDY a cero.
                if bloque = 1 and i = MUESTRAS/2 + 1 then
                    for ciclo in 1 to CICLOS_DRDY loop
                        wait until rising_edge(CLK200);
                    end loop;
                end if;

                -- El dato se mantiene estable antes del flanco de captura.
                for ciclo in 1 to CICLOS_DRDY-1 loop
                    wait until rising_edge(CLK200);
                end loop;
                DRDY <= '1';
                wait until rising_edge(CLK200);
                DRDY <= '0';
            end loop;

        end loop;

        wait;
    end process;

end Behavioral;
