----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date:
-- Design Name: MAV por bloques de 65536 muestras
-- Module Name: tb_mav_bloques - Behavioral
-- Project Name: Practica final DCSE
-- Target Devices: xc7z010clg400-1 (Zybo Z7-10)
-- Tool Versions: Vivado 2019.2
-- Description: Comprueba el MAV, la cadencia de publicacion y el reset.
--
-- Dependencies: MAV_ADC.vhd
--
-- Revision:
-- Revision 0.02 - Organizacion y comentarios del banco de pruebas
-- Additional Comments: Compartido por la parte basica y la avanzada.
--
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_mav_bloques is
end tb_mav_bloques;
architecture Behavioral of tb_mav_bloques is
    signal clk : std_logic := '0';
    signal rst, drdy : std_logic := '0';
    signal sample, mav : std_logic_vector(11 downto 0) := (others => '0');
    signal valid : std_logic;
    signal done : boolean := false;
begin
    -- Reloj de 200 MHz. Se detiene cuando terminan las comprobaciones.
    P_CLK: process
    begin
        while not done loop
            wait for 2.5 ns;
            clk <= not clk;
        end loop;
        wait;
    end process;
    -- El banco controla el reset y DRDY de forma independiente.
    UUT: entity work.MAV_ADC
        port map (
            CLK200  => clk,
            nRST    => rst,
            DRDY    => drdy,
            DATA_IN => sample,
            MAV     => mav,
            VALID   => valid
        );
    process
        variable previous : natural := 0;
        -- Aplica una entrada y comprueba la salida despues del flanco activo.
        procedure cycle(value : natural; ready, expected_valid : std_logic; expected : natural) is
        begin
            wait until falling_edge(clk);
            sample <= std_logic_vector(to_unsigned(value, 12));
            drdy <= ready;
            wait until rising_edge(clk);
            wait for 1 ns;
            assert valid = expected_valid report "VALID en ciclo incorrecto" severity failure;
            assert unsigned(mav) = expected report "MAV incorrecto" severity failure;
        end procedure;
        -- Comprueba el valor retenido y VALID en cada ciclo de un bloque.
        procedure run_block(value, expected : natural; alternate : boolean := false) is
            variable reading : natural;
        begin
            for i in 1 to 65536 loop
                reading := value;
                if alternate and i mod 2 = 1 then reading := 0; end if;
                if i mod 257 = 0 then cycle(4095, '0', '0', previous); end if;
                if i = 65536 then
                    cycle(reading, '1', '1', expected);
                else
                    cycle(reading, '1', '0', previous);
                end if;
            end loop;
            previous := expected;
            report "PASS bloque: MAV=" & integer'image(expected);
        end procedure;
    begin
        wait for 1 ns;
        assert unsigned(mav) = 0 and valid = '0' severity failure;
        rst <= '1';
        -- Bloques consecutivos con tres constantes y un patron alternado.
        run_block(0, 0);
        run_block(2048, 2048);
        run_block(4095, 4095);
        run_block(4095, 2047, true);
        cycle(4095, '0', '0', previous);
        -- Interrumpe un bloque con un reset y empieza el conteo desde cero.
        for i in 1 to 123 loop
            cycle(4095, '1', '0', previous);
        end loop;
        rst <= '0';
        wait for 1 ns;
        assert unsigned(mav) = 0 and valid = '0' report "Reset asincrono incorrecto" severity failure;
        previous := 0;
        rst <= '1';
        run_block(2048, 2048);
        cycle(0, '0', '0', previous);
        report "PASS contador, continuidad, pausas, reset y ancho VALID";
        done <= true;
        wait;
    end process;
end Behavioral;
