library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sync_rules_tb is
end entity;

architecture RTL of sync_rules_tb is
  signal clk, rst, rst_n   : std_logic := '0';
  signal stop              : boolean := false;
  signal cnt_out           : std_logic_vector(7 downto 0);
  signal inp               : std_logic_vector(7 downto 0) := (others => '0');
  signal reg               : std_logic;
  signal d, q2a, qb2a, q1b, qb1b : std_logic := '0';
  signal q_s1, q_s2, q_s3  : std_logic;
  signal en, q_en          : std_logic := '0';
  signal entree, fm, fd    : std_logic := '0';
  signal led               : std_logic;
  signal button, debounced : std_logic := '0';
begin
  U1 : entity work.COUNTER  port map (clk, rst, cnt_out);
  U2 : entity work.and_reg  port map (clk, inp, reg);
  U3 : entity work.bascule_D(two_ff) port map (clk, d, q2a, qb2a);
  U4 : entity work.bascule_D(one_ff) port map (clk, d, q1b, qb1b);
  U5 : entity work.edge_styles port map (clk, rst, d, q_s1, q_s2, q_s3);
  U6 : entity work.bascule_en  port map (clk, rst, d, en, q_en);
  U7 : entity work.detect_fronts port map (clk, rst_n, entree, fm, fd);
  U8 : entity work.bouton_led    port map (clk, rst_n, entree, led);
  -- small generics so the simulation is short: stable for 1000*5/1000 = 5 cycles
  U9 : entity work.debounce generic map (clk_freq => 1000, stable_time => 5)
         port map (clk, rst_n, button, debounced);

  clock : process
  begin
    while not stop loop
      clk <= '0'; wait for 5 ns;
      clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  stimulus : process
    procedure tick is begin wait until falling_edge(clk); end procedure;
  begin
    rst <= '1'; rst_n <= '0'; tick; rst <= '0'; rst_n <= '1';

    -- COUNTER: 5 edges -> 5
    for k in 1 to 5 loop tick; end loop;
    assert unsigned(cnt_out) = 5 report "COUNTER" severity error;

    -- and_reg: REG = AND of the 8 inputs, one cycle later
    inp <= x"FF"; tick; assert reg = '1' report "and_reg all ones" severity error;
    inp <= x"FE"; tick; assert reg = '0' report "and_reg one zero" severity error;

    -- bascule_D: both architectures give the same Q / QB
    d <= '1'; tick;
    assert q2a = '1' and qb2a = '0' and q1b = '1' and qb1b = '0' report "bascule_D" severity error;
    -- the 3 edge styles agree
    assert q_s1 = '1' and q_s2 = '1' and q_s3 = '1' report "edge styles" severity error;

    -- enable: Q only follows D when enable = 1
    en <= '0'; d <= '1'; tick; assert q_en = '0' report "enable=0 must hold" severity error;
    en <= '1'; tick;            assert q_en = '1' report "enable=1 must load" severity error;

    -- edge detector: one pulse of ONE cycle per edge
    entree <= '1'; tick;
    assert fm = '1' and fd = '0' report "fm pulse" severity error;
    tick;
    assert fm = '0' report "fm lasts one cycle only" severity error;
    assert led = '1' report "LED toggled on press" severity error;
    entree <= '0'; tick;
    assert fd = '1' and fm = '0' report "fd pulse" severity error;
    tick;
    assert fd = '0' report "fd lasts one cycle only" severity error;
    assert led = '1' report "LED unchanged on release" severity error;
    entree <= '1'; tick; tick;
    assert led = '0' report "LED toggled again on 2nd press" severity error;

    -- debounce: bounces (shorter than 5 cycles) are ignored
    button <= '1'; tick; button <= '0'; tick; button <= '1'; tick; button <= '0'; tick;
    for k in 1 to 10 loop tick; end loop;
    assert debounced = '0' report "bounces must be ignored" severity error;
    button <= '1';
    for k in 1 to 10 loop tick; end loop;
    assert debounced = '1' report "stable press accepted" severity error;

    report "sync_rules_tb finished" severity note;
    stop <= true;
    wait;
  end process;
end architecture;
