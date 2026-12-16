----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.10.2026 17:50:13
-- Design Name: 
-- Module Name: Integracion_sin_Axi - Behavioral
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

entity Integracion_sin_Axi is
    Port (
        CLK100       : in STD_LOGIC;
        nRST         : in STD_LOGIC;
        START_in     : in STD_LOGIC;
        wr_ena       : in STD_LOGIC;
        addr_wr      : in STD_LOGIC_VECTOR(13 downto 0);
        data_in      : in STD_LOGIC_VECTOR(11 downto 0);
        D1           : out STD_LOGIC;
        nSYNC        : out STD_LOGIC;
        CLK_OUT      : out STD_LOGIC
    );
end Integracion_sin_Axi;

architecture Behavioral of Integracion_sin_Axi is

    --señales para conectar los módulos
    signal addr_rd : STD_LOGIC_VECTOR(13 downto 0);
    signal data_out : STD_LOGIC_VECTOR(11 downto 0);
    signal START_addr : STD_LOGIC;
    signal START_DAC : STD_LOGIC;
    signal DONE : STD_LOGIC;

    component MemRAM is
        generic (
            d_width : integer := 12;
            addr_width : integer := 14
        );
        Port (
            clk      : in STD_LOGIC;
            wr_ena   : in STD_LOGIC;
            addr_rd  : in STD_LOGIC_VECTOR(13 downto 0);
            addr_wr  : in STD_LOGIC_VECTOR(13 downto 0);
            data_in  : in STD_LOGIC_VECTOR(11 downto 0);
            data_out : out STD_LOGIC_VECTOR(11 downto 0)
        );
    end component;

    component AddrCtrl is
        Port (
            clk100  : in STD_LOGIC;
            nRST    : in STD_LOGIC;
            DONE    : in STD_LOGIC;
            addr_rd : out STD_LOGIC_VECTOR(13 downto 0);
            START   : out STD_LOGIC
        );
    end component;

    component DAC_Controller is
        Port (
            CLK100  : in STD_LOGIC;
            nRST    : in STD_LOGIC;
            START   : in STD_LOGIC;
            DATA1   : in STD_LOGIC_VECTOR(11 downto 0);
            DONE    : out STD_LOGIC;
            D1      : out STD_LOGIC;
            nSYNC   : out STD_LOGIC;
            CLK_OUT : out STD_LOGIC
        );
    end component;

begin
    U1: MemRAM
    port map (
        clk      => CLK100,
        wr_ena   => wr_ena,
        addr_rd  => addr_rd,
        addr_wr  => addr_wr,
        data_in  => data_in,
        data_out => data_out
    );

    U2: AddrCtrl
    port map (
        clk100  => CLK100,
        nRST    => nRST,
        DONE    => DONE,
        addr_rd => addr_rd,
        START   => START_addr
    );

    --unimos los dos START
    START_DAC <= START_addr or START_in;

    U3: DAC_Controller
    port map (
        CLK100  => CLK100,
        nRST    => nRST,
        START   => START_DAC,
        DATA1   => data_out,
        DONE    => DONE,
        D1      => D1,
        nSYNC   => nSYNC,
        CLK_OUT => CLK_OUT
    );

end Behavioral;
