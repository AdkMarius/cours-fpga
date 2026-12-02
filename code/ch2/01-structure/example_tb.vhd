-- Checks that the 3 versions give the same truth table,
-- and that it equals the simplified form  not A or not B or not C.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity example_tb is
end entity;

architecture RTL of example_tb is
  signal A, B, C    : std_logic := '0';
  signal Y1, Y2, Y3 : std_logic;
begin
  U1 : entity work.Example  port map (A => A, B => B, C => C, Y => Y1);
  U2 : entity work.Example2 port map (A => A, B => B, C => C, Y => Y2);
  U3 : entity work.Example3 port map (A => A, B => B, C => C, Y => Y3);

  stimulus : process
    variable v        : unsigned(2 downto 0);
    variable expected : std_logic;
  begin
    for i in 0 to 7 loop
      v := to_unsigned(i, 3);
      A <= v(2); B <= v(1); C <= v(0);
      wait for 10 ns;
      expected := (not v(2)) or (not v(1)) or (not v(0));
      assert Y1 = expected report "archi1 wrong" severity error;
      assert Y2 = expected report "archi2 wrong" severity error;
      assert Y3 = expected report "archi3 wrong" severity error;
    end loop;
    report "example_tb finished" severity note;
    wait;
  end process;
end architecture;
