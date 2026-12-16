----------------------------------------------------------------------------------
-- Module Name: tb_cadencia - Behavioral
-- Description: Comprueba la temporizacion del ADC en adquisicion continua.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_cadencia is
end tb_cadencia;

architecture Behavioral of tb_cadencia is

    constant clk_period : time := 5 ns;

    signal CLK200 : STD_LOGIC := '0';
    signal nRST   : STD_LOGIC := '0';
    signal START  : STD_LOGIC := '0';
    signal CS     : STD_LOGIC := '0';
    signal DRDY   : STD_LOGIC := '0';
    signal SCLK   : STD_LOGIC := '0';

    signal fin : boolean := false;

begin

    -- Para comprobar los tiempos basta con dejar las dos entradas de datos a cero.
    UUT: entity work.ADC_Controller
        port map (
            CLK200 => CLK200,
            nRST   => nRST,
            START  => START,
            D0     => '0',
            D1     => '0',
            CS     => CS,
            DRDY   => DRDY,
            SCLK   => SCLK,
            DATA0  => open,
            DATA1  => open
        );

    CLK200 <= not CLK200 after clk_period/2 when not fin else '0';

    -- START se mantiene activo para encadenar las conversiones.
    nRST  <= '1' after 20 ns;
    START <= '1' after 51 ns;

    comprobar_trama: process
        variable ultimo_drdy   : time := 0 ns;
        variable ultima_bajada : time := 0 ns;
        variable ultimo_cs     : time := 0 ns;
        variable ultima_subida : time := 0 ns;
        variable muestras      : natural := 0;
        variable flancos       : natural := 0;
    begin
        wait on DRDY, CS, SCLK;

        -- CS baja al empezar cada trama.
        if falling_edge(CS) then
            if muestras > 0 then
                assert now - ultima_bajada = 170 ns severity failure;
            end if;
            if muestras > 1 then
                assert now - ultimo_cs = 1000 ns severity failure;
            end if;
            flancos := 0;
            ultimo_cs := now;
            ultima_subida := 0 ns;
        end if;

        -- SCLK tiene un periodo de 50 ns y permanece 25 ns a nivel alto.
        if rising_edge(SCLK) then
            if ultima_subida /= 0 ns then
                assert now - ultima_subida = 50 ns severity failure;
            end if;
            ultima_subida := now;
        end if;

        if falling_edge(SCLK) and CS = '0' then
            assert now - ultima_subida = 25 ns severity failure;
            ultima_bajada := now;
            flancos := flancos + 1;
        end if;

        -- DRDY indica que ya se han recibido los 16 bits de la trama.
        if rising_edge(DRDY) then
            assert flancos = 16 and now - ultima_bajada = 10 ns severity failure;
            if muestras > 0 then
                assert now - ultimo_drdy = 1000 ns severity failure;
            end if;
            ultimo_drdy := now;
            muestras := muestras + 1;
        end if;

        if falling_edge(DRDY) and muestras > 0 then
            assert now - ultimo_drdy = 5 ns severity failure;
            if muestras = 10 then
                report "PASS: 10 DRDY; periodo 1000 ns; ancho 5 ns; 16 bajadas SCLK de 50 ns; separacion final-CS 170 ns";
                fin <= true;
                wait;
            end if;
        end if;
    end process;

    -- Si faltan pulsos de DRDY, la prueba termina por tiempo agotado.
    tiempo_limite: process
    begin
        wait for 20 us;
        assert fin report "Timeout" severity failure;
        wait;
    end process;

end Behavioral;
