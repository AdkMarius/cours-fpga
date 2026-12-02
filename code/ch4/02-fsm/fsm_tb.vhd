-- Checks every FSM cycle by cycle. Rising edges at 5, 15, 25 ... ns;
-- the stimulus changes inputs and checks outputs on FALLING edges.
library ieee;
use ieee.std_logic_1164.all;

entity fsm_tb is
end entity;

architecture RTL of fsm_tb is
  signal clk, reset, start : std_logic := '0';
  signal stop_sim          : boolean := false;
  signal F_moore, G_moore, F_mealy, G_mealy, F_so, G_so : std_logic;
  signal S_var, S_sig      : std_logic;
  signal ss, clr           : std_logic := '0';
  signal cnt_en, cnt_clr   : std_logic;

  procedure tick(signal c : in std_logic) is
  begin
    wait until falling_edge(c);
  end procedure;
begin
  U1 : entity work.MOORE_FSM     port map (reset, clk, start, F_moore, G_moore);
  U2 : entity work.MEALY_FSM     port map (reset, clk, start, F_mealy, G_mealy);
  U3 : entity work.MOORE_FSM_SO  port map (reset, clk, start, F_so, G_so);
  U4 : entity work.MOORE_FSM_SO2 port map (reset, clk, start, S_var);
  U5 : entity work.MEALY_FSM_SO3 port map (reset, clk, start, S_sig);
  U6 : entity work.WatchController port map (clk, reset, ss, clr, cnt_en, cnt_clr);

  clock : process
  begin
    while not stop_sim loop
      clk <= '0'; wait for 5 ns;
      clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  stimulus : process
  begin
    reset <= '1'; tick(clk); reset <= '0';

    ------------------------------------------------ Moore / Mealy / sync outputs
    -- in Idle, Start = 1 : Mealy F reacts IMMEDIATELY (before the edge)
    start <= '1'; wait for 1 ns;
    assert F_mealy = '1' report "Mealy: F=1 as soon as Start=1 in Idle" severity error;
    assert F_moore = '0' report "Moore: F still 0 in Idle" severity error;
    tick(clk);                                   -- edge: Idle -> Go1
    start <= '0'; wait for 1 ns;
    assert F_moore = '1' and G_moore = '0' report "Moore Go1: F=1" severity error;
    assert F_so    = '1' and G_so    = '0' report "SO Go1: F=1"    severity error;
    assert G_mealy = '1' report "Mealy in Go1: G=1 (transition Go1->Go2)" severity error;
    tick(clk);                                   -- edge: Go1 -> Go2
    assert G_moore = '1' and F_moore = '0' report "Moore Go2: G=1" severity error;
    assert G_so    = '1' and F_so    = '0' report "SO Go2: G=1"    severity error;
    tick(clk);                                   -- edge: Go2 -> Idle
    assert F_moore = '0' and G_moore = '0' and F_so = '0' and G_so = '0'
      report "back to Idle: outputs 0" severity error;

    ------------------------------------------------ counter FSMs (both versions)
    -- (the first Start pulse also woke these two machines: reset them first)
    reset <= '1'; tick(clk); reset <= '0';
    -- Go1 must last exactly 10 clock cycles before S = 1
    start <= '1'; tick(clk); start <= '0';       -- now in Go1
    for k in 1 to 9 loop
      tick(clk);
      assert S_var = '0' and S_sig = '0' report "S too early" severity error;
    end loop;
    tick(clk);                                   -- 10th edge in Go1
    assert S_var = '1' report "variable version: S=1 after 10 cycles" severity error;
    assert S_sig = '1' report "signal version (cnt=9): S=1 after 10 cycles" severity error;
    tick(clk);
    assert S_var = '0' and S_sig = '0' report "Go2 -> Idle: S=0" severity error;

    ------------------------------------------------ watch controller
    ss <= '1'; tick(clk);                        -- Stopped -> Start
    assert cnt_en = '1' report "Start: Cnt_en=1" severity error;
    tick(clk);                                   -- button still held: stay in Start
    assert cnt_en = '1' severity error;
    ss <= '0'; tick(clk);                        -- Start -> Running
    assert cnt_en = '1' report "Running: Cnt_en=1" severity error;
    ss <= '1'; tick(clk);                        -- Running -> Stop
    assert cnt_en = '0' report "Stop: Cnt_en=0" severity error;
    ss <= '0'; tick(clk);                        -- Stop -> Stopped
    clr <= '1'; tick(clk);                       -- Stopped -> Cleared
    assert cnt_clr = '1' report "Cleared: Cnt_clr=1" severity error;
    clr <= '0'; tick(clk);                       -- Cleared -> Stopped
    assert cnt_clr = '0' and cnt_en = '0' report "Stopped: both 0" severity error;

    report "fsm_tb finished" severity note;
    stop_sim <= true;
    wait;
  end process;
end architecture;
