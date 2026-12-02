library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity components_tb is
end entity;

architecture RTL of components_tb is
  signal X, Y, C, S        : std_logic := '0';
  signal J, K, L, M, N, P, Q : std_logic := '0';
begin
  HA : entity work.HALFADDER port map (X => X, Y => Y, C => C, S => S);
  LG : entity work.LOGIC     port map (J, K, L, M, N, P, Q);

  stimulus : process
    variable v  : unsigned(4 downto 0);
    variable sv : std_logic;
  begin
    -- half adder: 4 combinations
    for idx in 0 to 3 loop
      v := to_unsigned(idx, 5);
      X <= v(1); Y <= v(0);
      wait for 10 ns;
      assert S = (v(1) xor v(0)) report "HALFADDER sum wrong"   severity error;
      assert C = (v(1) nand v(0)) report "HALFADDER C wrong" severity error;
    end loop;
    -- LOGIC: 32 combinations
    for idx in 0 to 31 loop
      v := to_unsigned(idx, 5);
      J <= v(4); K <= v(3); L <= v(2); M <= v(1); N <= v(0);
      wait for 10 ns;
      sv := (v(4) and v(3)) or v(2);
      assert P = sv                       report "LOGIC P wrong" severity error;
      assert Q = ((sv and v(1)) or v(0))  report "LOGIC Q wrong" severity error;
    end loop;
    report "components_tb finished" severity note;
    wait;
  end process;
end architecture;
