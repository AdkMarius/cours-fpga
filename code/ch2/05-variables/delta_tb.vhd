-- The delta-delay exercise: run it and read the reports in the transcript.
-- In the wave window use "Expanded Delta Time Mode" to see the deltas.
library ieee;
use ieee.std_logic_1164.all;

entity testbench is
end entity;

architecture arch of testbench is
  signal A : std_logic := '0';
  signal S : std_logic := '0';
  signal T : std_logic := '0';
begin
  stimuli : process
  begin
    wait for 10 ns;
    A <= '1';
    wait;
  end process;

  p1 : process (A, S)
    variable V : std_logic;
  begin
    V := A;      -- variable: immediate
    S <= V;      -- signal: scheduled for the next delta
    V := S;      -- reads the CURRENT (old) value of S
    T <= V;
    report "p1 run: A=" & std_logic'image(A) & " S=" & std_logic'image(S) &
           " V=" & std_logic'image(V);
  end process;

  check : process
  begin
    wait for 11 ns;            -- long after all deltas have settled
    assert S = '1' and T = '1' report "final values should be S=1, T=1" severity error;
    report "delta_tb finished" severity note;
    wait;
  end process;
end architecture;
