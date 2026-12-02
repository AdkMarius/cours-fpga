-- Exhaustive test of MUX21 (3 architectures), MUX41 (2 architectures)
-- and Example4 (2 architectures).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity concurrent_tb is
end entity;

architecture RTL of concurrent_tb is
  signal A, B, SEL      : std_logic := '0';
  signal Y_tt, Y_c, Y_s : std_logic;
  signal I              : std_logic_vector(3 downto 0) := (others => '0');
  signal S2             : std_logic_vector(1 downto 0) := "00";
  signal Y4_c, Y4_s     : std_logic;
  signal E4_c, E4_s     : std_logic;
begin
  -- Same entity, choose the architecture between parentheses
  M1 : entity work.MUX21(TRUTH_TABLE) port map (A, B, SEL, Y_tt);
  M2 : entity work.MUX21(CONDITIONAL) port map (A, B, SEL, Y_c);
  M3 : entity work.MUX21(SELECTIVE)   port map (A, B, SEL, Y_s);

  M4 : entity work.MUX41(CONDITIONAL) port map (I, S2, Y4_c);
  M5 : entity work.MUX41(SELECTIVE)   port map (I, S2, Y4_s);

  E1 : entity work.Example4(archi4) port map (A, B, E4_c);
  E2 : entity work.Example4(archi6) port map (A, B, E4_s);

  stimulus : process
    variable v   : unsigned(2 downto 0);
    variable exp : std_logic;
    variable w   : unsigned(5 downto 0);
  begin
    -- MUX21 + Example4: all 8 combinations of SEL, A, B
    for k in 0 to 7 loop
      v := to_unsigned(k, 3);
      SEL <= v(2); A <= v(1); B <= v(0);
      wait for 10 ns;
      if v(2) = '0' then exp := v(1); else exp := v(0); end if;
      assert Y_tt = exp and Y_c = exp and Y_s = exp
        report "MUX21 mismatch" severity error;
      assert E4_c = (v(1) xor v(0)) and E4_s = (v(1) xor v(0))
        report "Example4 mismatch" severity error;
    end loop;

    -- MUX41: all 64 combinations of I (4 bits) and SEL (2 bits)
    for k in 0 to 63 loop
      w := to_unsigned(k, 6);
      I  <= std_logic_vector(w(5 downto 2));
      S2 <= std_logic_vector(w(1 downto 0));
      wait for 10 ns;
      exp := w(2 + to_integer(w(1 downto 0)));
      assert Y4_c = exp and Y4_s = exp report "MUX41 mismatch" severity error;
    end loop;

    report "concurrent_tb finished" severity note;
    wait;
  end process;
end architecture;
