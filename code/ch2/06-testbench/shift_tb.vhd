-- Testbench of the shift register (with assert checks).
-- Clock period 10 ns, rising edges at 5, 15, 25, ... ns.
library ieee;
use ieee.std_logic_1164.all;

entity shift_tb is
end entity;

architecture arch of shift_tb is
  signal clk, rst, s_in, s_out : std_logic;
  signal s_out_for, s_out_while : std_logic;
  signal stop : boolean := false;
begin
  -- Unit Under Test (+ the two other architectures, for comparison)
  shift : entity work.registre_decalage(RTL)
    port map (clk => clk, rst => rst, serial_in => s_in, serial_out => s_out);
  shift_for : entity work.registre_decalage(RTL_for)
    port map (clk => clk, rst => rst, serial_in => s_in, serial_out => s_out_for);
  shift_while : entity work.registre_decalage(RTL_while)
    port map (clk => clk, rst => rst, serial_in => s_in, serial_out => s_out_while);

  -- Reset generator using "after" (2nd method)
  ResetGenerator : process
  begin
    rst <= '0', '1' after 2 ns, '0' after 4 ns;
    wait;
  end process;

  -- Clock generator: runs until stop = true, then waits forever
  ClockGenerator : process
  begin
    while not stop loop
      clk <= '0'; wait for 5 ns;
      clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  -- Stimuli: send 0, 1, 1, 0, 1 and check that each bit comes out 3 edges later
  stimuli : process
  begin
    s_in <= '0';  wait for 10 ns;
    s_in <= '1';  wait for 10 ns;
    s_in <= '1';  wait for 10 ns;
    s_in <= '0';  wait for 10 ns;
    assert s_out = '0' report "s_out should be 0 here" severity warning;
    s_in <= '1';  wait for 10 ns;
    assert s_out = '1' report "s_out should be 1 here" severity warning;
    wait for 10 ns;
    assert s_out = '1' report "s_out should be 1 here" severity warning;
    wait for 10 ns;
    assert s_out = '0' report "s_out should be 0 here" severity warning;
    wait for 10 ns;
    assert s_out = '1' report "s_out should be 1 here" severity warning;
    wait for 10 ns;
    stop <= true;
    report "shift_tb finished" severity note;
    wait;
  end process;

  -- The three architectures must always agree
  compare : process (clk)
  begin
    if falling_edge(clk) then
      assert s_out = s_out_for and s_out = s_out_while
        report "architectures disagree" severity error;
    end if;
  end process;
end architecture;
