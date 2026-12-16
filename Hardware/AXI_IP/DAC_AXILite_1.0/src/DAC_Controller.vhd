----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 15:14:08
-- Design Name: 
-- Module Name: DAC_Controller - Behavioral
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

entity DAC_Controller is
    port (
        CLK100  : in  std_logic;
        nRST    : in  std_logic;
        START   : in  std_logic;
        DATA1   : in  std_logic_vector(11 downto 0);

        DONE    : out std_logic;
        D1      : out std_logic;
        nSYNC   : out std_logic;
        CLK_OUT : out std_logic
    );
end DAC_Controller;

architecture Behavioral of DAC_Controller is

    --señales para conectar los modulos
    signal clkDiv   : STD_LOGIC;
    signal LoadData : STD_LOGIC;
    signal enShift  : STD_LOGIC;

    component Prescaler is
        Port (
            CLK100 : in STD_LOGIC;
            nRST   : in STD_LOGIC;
            clkDiv : out STD_LOGIC
        );
    end component;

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

    component Shift_Register is
        Port (
            clkDiv   : in STD_LOGIC;
            DATA1    : in STD_LOGIC_VECTOR(11 downto 0);
            LoadData : in STD_LOGIC;
            enShift  : in STD_LOGIC;
            D1       : out STD_LOGIC
        );
    end component;

begin
    U1: Prescaler
    port map (
        CLK100 => CLK100,
        nRST   => nRST,
        clkDiv => clkDiv
    );
    U2: FSM_DAC
    port map (
        clkDiv   => clkDiv,
        nRST     => nRST,
        START    => START,
        LoadData => LoadData,
        enShift  => enShift,
        DONE     => DONE,
        nSYNC    => nSYNC
    );
    
    U3: Shift_Register
    port map (
        clkDiv   => clkDiv,
        DATA1    => DATA1,
        LoadData => LoadData,
        enShift  => enShift,
        D1       => D1
    );

    CLK_OUT <= clkDiv;

end Behavioral;
