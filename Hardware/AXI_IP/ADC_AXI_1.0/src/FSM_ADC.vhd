----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10.11.2026 17:08:08
-- Design Name: 
-- Module Name: FSM_ADC - Behavioral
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

entity FSM_ADC is
    Port (
        CLK200 : in STD_LOGIC;
        nRST   : in STD_LOGIC;
        START  : in STD_LOGIC;
        clkDiv : in STD_LOGIC;
        
        D0     : in STD_LOGIC;
        D1     : in STD_LOGIC;

        CS     : out STD_LOGIC;
        DRDY   : out STD_LOGIC;
        SCLK   : out STD_LOGIC;

        DATA0  : out STD_LOGIC_VECTOR(11 downto 0);
        DATA1  : out STD_LOGIC_VECTOR(11 downto 0)
    );
end FSM_ADC;

architecture Behavioral of FSM_ADC is

    -- Estados de la maquina de estados
    type estados_adc is (HOLD, FPorch, SHIFTING, BPorch);

    signal e_act, e_sig : estados_adc;

    -- Contadores utilizados para controlar los tiempos de cada estado
    signal cnt : integer range 0 to 30 := 0;
    signal cntData : integer range 0 to 16 := 0;

    -- Senales utilizadas para controlar el desplazamiento de los datos
    signal enShift : STD_LOGIC := '0';
    signal clkDiv_ant : STD_LOGIC := '0';
    
    --registros de desplazamiento
    signal reg_D0 : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    signal reg_D1 : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');

begin
  -- Mostramos los 12 bits correspondientes a cada conversion
    DATA0 <= reg_D0(11 downto 0);
    DATA1 <= reg_D1(11 downto 0);
    -- Actualizacion del estado en cada flanco de subida del reloj
    P_SEQ_FSM: Process (nRST, CLK200)
    begin

        if nRST = '0' then
            e_act <= HOLD;

        elsif CLK200'event and CLK200 = '1' then
            e_act <= e_sig;

        end if;

    end process;


    -- Control de las transiciones y de las salidas de la maquina de estados
    P_COMB_FSM: Process (e_act, START, cnt, cntData, clkDiv, enShift)
    begin

        e_sig <= e_act;

        case e_act is

            when HOLD =>

                CS   <= '1';
                DRDY <= '0';
                SCLK <= '0';
            
                if START = '1' and cnt = 30 then
                    e_sig <= FPorch;
            end if;


            when FPorch =>

                CS   <= '0';
                DRDY <= '0';
                SCLK <= '0';

                if cnt = 3 then
                    e_sig <= SHIFTING;
                end if;


            when SHIFTING =>

                CS   <= '0';
                DRDY <= '0';
                SCLK <= clkDiv and enShift;

                if cntData = 16 then
                    e_sig <= BPorch;
                end if;


            when BPorch =>

                CS   <= '0';
                DRDY <= '1';
                SCLK <= '0';

                if cnt = 1 then
                    e_sig <= HOLD;
                end if;

        end case;

    end process;


    -- Contador que controla el tiempo de FPorch y BPorch
    P_CNT: Process (nRST, CLK200)
    begin

        if nRST = '0' then
            cnt <= 0;

        elsif CLK200'event and CLK200 = '1' then

            case e_act is

                when HOLD =>

                    if START = '1' then
                
                        if cnt < 30 then
                            cnt <= cnt + 1;
                        else
                            cnt <= 1;
                    end if;
        
                    else
                    cnt <= 0;
                    end if;


                when FPorch =>

                    if cnt < 3 then
                        cnt <= cnt + 1;
                    else
                        cnt <= 0;
                    end if;


                when SHIFTING =>

                    if cntData = 16 then
                        cnt <= 1;
                    else
                        cnt <= 0;
                    end if;


                when BPorch =>

                    cnt <= 0;

            end case;

        end if;

    end process;


    -- Cuenta los ciclos completos del reloj durante la adquisicion
    P_CNTDATA: Process (nRST, CLK200)
    begin

        if nRST = '0' then
            cntData <= 0;
            enShift <= '0';
            clkDiv_ant <= '0';

        elsif CLK200'event and CLK200 = '1' then

            clkDiv_ant <= clkDiv;

            if e_act = SHIFTING then

                -- Se habilita la comunicacion cuando el reloj esta a cero
                if clkDiv = '0' then
                    enShift <= '1';
                end if;

                -- Se incrementa el contador al detectar un flanco de bajada
                if enShift = '1' and clkDiv_ant = '1' and clkDiv = '0' then

                    if cntData < 16 then
                        cntData <= cntData + 1;
                    end if;

                end if;

            else

                cntData <= 0;
                enShift <= '0';

            end if;

        end if;

    end process;
    
    
    -- Registros que almacenan los datos recibidos de los dos canales
    P_SHIFT: Process (nRST, clkDiv)
    begin

        if nRST = '0' then
            reg_D0 <= (others => '0');
            reg_D1 <= (others => '0');

        elsif clkDiv'event and clkDiv = '0' then

            if e_act = SHIFTING and enShift = '1' then

                reg_D0 <= reg_D0(14 downto 0) & D0;
                reg_D1 <= reg_D1(14 downto 0) & D1;

            end if;

        end if;

    end process;

end Behavioral;
