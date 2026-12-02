-- Counts the glitches: a "glitch" is any change of an output that should stay constant.
library ieee;
use ieee.std_logic_1164.all;

entity hazard_tb is
end entity;

architecture sim of hazard_tb is
  signal e, s                : std_logic := '0';
  signal a                   : std_logic := '1';
  signal b, c                : std_logic := '1';
  signal F_min, F_cons       : std_logic;
  signal armed               : boolean := false;
  signal glitch_s, glitch_min, glitch_cons : natural := 0;
begin
  U1 : entity work.simple_hazard port map (e, s);
  U2 : entity work.hazard_fix(minimal)   port map (a, b, c, F_min);
  U3 : entity work.hazard_fix(consensus) port map (a, b, c, F_cons);

  -- count every rising edge of s, and every falling edge of F (they should never happen)
  count_s : process (s)
  begin
    if armed and s = '1' then glitch_s <= glitch_s + 1; end if;
  end process;
  count_f : process (F_min, F_cons)
  begin
    if armed and F_min'event and F_min = '0' then glitch_min <= glitch_min + 1; end if;
    if armed and F_cons'event and F_cons = '0' then glitch_cons <= glitch_cons + 1; end if;
  end process;

  process
  begin
    wait for 20 ns;                          -- let everything settle
    armed <= true;
    e <= '1'; wait for 20 ns;                -- e: 0 -> 1 : glitch on s
    e <= '0'; wait for 20 ns;
    a <= '0'; wait for 20 ns;                -- a: 1 -> 0 : glitch on F_min
    a <= '1'; wait for 20 ns;
    assert glitch_s = 1    report "s should glitch once (on e rising)" severity error;
    assert glitch_min >= 1 report "minimal form should glitch" severity error;
    assert glitch_cons = 0 report "consensus form must NOT glitch" severity error;
    report "hazard_tb finished: glitches on s=" & integer'image(glitch_s) &
           ", F minimal=" & integer'image(glitch_min) &
           ", F consensus=" & integer'image(glitch_cons) severity note;
    wait;
  end process;
end architecture;
