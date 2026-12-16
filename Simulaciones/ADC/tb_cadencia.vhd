library ieee;
use ieee.std_logic_1164.all;
entity tb_cadencia is end;
architecture test of tb_cadencia is
  signal clk, rst, start, cs, sclk, drdy : std_logic := '0';
  signal done : boolean := false;
begin
  clk <= not clk after 2.5 ns when not done else '0';
  rst <= '1' after 20 ns;
  start <= '1' after 51 ns;
  dut: entity work.ADC_Controller port map(clk,rst,start,'0','0',cs,drdy,sclk,open,open);
  process
    variable previous, last_fall, last_cs, last_rise : time := 0 ns;
    variable pulses, edges : natural := 0;
  begin
    wait on drdy,cs,sclk;
    if falling_edge(cs) then
      if pulses>0 then assert now-last_fall=170 ns severity failure; end if;
      if pulses>1 then assert now-last_cs=1000 ns severity failure; end if;
      edges:=0; last_cs:=now; last_rise:=0 ns;
    end if;
    if rising_edge(sclk) then
      if last_rise/=0 ns then assert now-last_rise=50 ns severity failure; end if;
      last_rise:=now;
    end if;
    if falling_edge(sclk) and cs='0' then
      assert now-last_rise=25 ns severity failure;
      last_fall:=now; edges:=edges+1;
    end if;
    if rising_edge(drdy) then
      assert edges=16 and now-last_fall=10 ns severity failure;
      if pulses>0 then assert now-previous=1000 ns severity failure; end if;
      previous:=now; pulses:=pulses+1;
    end if;
    if falling_edge(drdy) and pulses>0 then
      assert now-previous=5 ns severity failure;
      if pulses=10 then
        report "PASS: 10 DRDY; periodo 1000 ns; ancho 5 ns; 16 bajadas SCLK de 50 ns; separacion final-CS 170 ns";
        done<=true;
        wait;
      end if;
    end if;
  end process;
  process begin
    wait for 20 us;
    assert done report "Timeout" severity failure;
    wait;
  end process;
end;
