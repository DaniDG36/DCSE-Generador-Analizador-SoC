----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 15:37:37
-- Design Name: 
-- Module Name: FSM_DAC - Behavioral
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
use IEEE.NUMERIC_STD.ALL;
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity FSM_DAC is
    Port (
        clkDiv   : in STD_LOGIC;
        nRST     : in STD_LOGIC;
        START    : in STD_LOGIC;
        LoadData : out STD_LOGIC;
        enShift  : out STD_LOGIC;
        DONE     : out STD_LOGIC;
        nSYNC    : out STD_LOGIC
    );
end FSM_DAC;

architecture Behavioral of FSM_DAC is

    type estados_FSM is (IDLE, ShiftOUT, SyncData);
    signal est_act, est_sig : estados_FSM;

    signal ShiftCounter : unsigned(3 downto 0);

begin
    -- secuencial
    -- guardamos el estado actual y contamos los bits
    process(clkDiv, nRST)
    begin
        if nRST = '0' then
            est_act <= IDLE;
            ShiftCounter <= (others => '0');

        elsif rising_edge(clkDiv) then
            est_act <= est_sig;

            -- Reiniciamos la cuenta cuando estamos en reposo
            if est_act = IDLE then
                ShiftCounter <= (others => '0');

            elsif est_act = ShiftOUT then
                if ShiftCounter < 15 then
                    ShiftCounter <= ShiftCounter + 1;
                end if;
            end if;
        end if;
    end process;

    -- combinacional
    -- segun el estado decidimos las salidas y el siguiente
    process(est_act, START, ShiftCounter)
    begin

        -- Valores por defecto
        est_sig <= est_act;
        LoadData <= '0';
        enShift <= '0';
        DONE <= '0';
        nSYNC <= '1';

        case est_act is

            when IDLE =>
                --se espera a que se active START
                LoadData <= '1';
                DONE <= '1';

                if START = '1' then
                    est_sig <= ShiftOUT;
                end if;

            when ShiftOUT =>
                --habilitamos el envio de los datos
                enShift <= '1';
                nSYNC <= '0';

                -- Cuando llegamos a 15 terminamos la trama
                if ShiftCounter = 15 then
                    est_sig <= SyncData;
                end if;

            when SyncData =>
                -- Esperamos a que START vuelva a cero
                if START = '0' then
                    est_sig <= IDLE;
                end if;

        end case;
    end process;

end Behavioral;
