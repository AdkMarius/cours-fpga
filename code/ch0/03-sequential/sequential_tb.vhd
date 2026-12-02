library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sequential_tb is
end entity;

architecture sim of sequential_tb is
  signal S, R, Q_rs, Qb_rs  : std_logic := '0';
  signal D, E, Q_latch      : std_logic := '0';
  signal CLK, Q_ms          : std_logic := '0';
  signal J, K, Q_jk         : std_logic := '0';
  signal CLR                : std_logic := '1';
  signal Q_rip, Q_10        : std_logic_vector(3 downto 0);
  signal stop               : boolean := false;
  signal seen_6, seen_4     : boolean := false;
  signal watching           : boolean := false;
begin
  U1 : entity work.rs_nor           port map (S, R, Q_rs, Qb_rs);
  U2 : entity work.d_latch          port map (D, E, Q_latch);
  U3 : entity work.dff_master_slave port map (D, CLK, Q_ms);
  U4 : entity work.jk_ff            port map (CLK, J, K, Q_jk);
  U5 : entity work.ripple_counter   port map (CLK, CLR, Q_rip);
  U6 : entity work.counter_mod10    port map (CLK, CLR, Q_10);

  clock : process
  begin
    while not stop loop
      CLK <= '0'; wait for 25 ns;
      CLK <= '1'; wait for 25 ns;
    end loop;
    wait;
  end process;

  -- record the transient states of the ripple counter between 7 and 8
  spy : process (Q_rip)
  begin
    if watching then
      if Q_rip = "0110" then seen_6 <= true; end if;
      if Q_rip = "0100" then seen_4 <= true; end if;
    end if;
  end process;

  stim : process
  begin
    ---------------- RS latch: set, memory, reset, memory
    S <= '1'; wait for 10 ns; assert Q_rs = '1' and Qb_rs = '0' report "SET" severity error;
    S <= '0'; wait for 10 ns; assert Q_rs = '1' report "MEMORY keeps 1" severity error;
    R <= '1'; wait for 10 ns; assert Q_rs = '0' and Qb_rs = '1' report "RESET" severity error;
    R <= '0'; wait for 10 ns; assert Q_rs = '0' report "MEMORY keeps 0" severity error;

    ---------------- D latch: transparent when E=1, frozen when E=0
    E <= '1'; D <= '1'; wait for 10 ns; assert Q_latch = '1' report "latch follows" severity error;
    D <= '0';           wait for 10 ns; assert Q_latch = '0' report "latch follows" severity error;
    D <= '1';           wait for 10 ns;
    E <= '0';           wait for 10 ns;
    D <= '0';           wait for 10 ns; assert Q_latch = '1' report "latch frozen" severity error;

    ---------------- master-slave DFF: Q changes only at the FALLING edge of CLK
    wait until rising_edge(CLK);
    D <= '1'; wait for 10 ns;
    assert Q_ms = '0' report "MS: no change while CLK=1" severity error;
    wait until falling_edge(CLK); wait for 10 ns;
    assert Q_ms = '1' report "MS: Q takes D at the falling edge" severity error;
    D <= '0'; wait for 10 ns;
    assert Q_ms = '1' report "MS: D changes while CLK=0 are ignored" severity error;

    ---------------- JK: set, toggle, toggle, reset, memory
    J <= '1'; K <= '0'; wait until rising_edge(CLK); wait for 1 ns; assert Q_jk = '1' severity error;
    J <= '1'; K <= '1'; wait until rising_edge(CLK); wait for 1 ns; assert Q_jk = '0' report "toggle" severity error;
                        wait until rising_edge(CLK); wait for 1 ns; assert Q_jk = '1' report "toggle" severity error;
    J <= '0'; K <= '1'; wait until rising_edge(CLK); wait for 1 ns; assert Q_jk = '0' report "reset" severity error;
    J <= '0'; K <= '0'; wait until rising_edge(CLK); wait for 1 ns; assert Q_jk = '0' report "memory" severity error;

    ---------------- counters
    wait until falling_edge(CLK); wait for 1 ns;
    CLR <= '0';
    -- after 7 clock cycles both counters show 7
    for k in 1 to 7 loop wait until falling_edge(CLK); end loop;
    wait for 20 ns;
    assert unsigned(Q_rip) = 7 report "ripple = 7" severity error;
    watching <= true;
    wait until falling_edge(CLK);            -- 7 -> 8 : ripple through 6, 4, 0
    wait for 20 ns;
    assert unsigned(Q_rip) = 8 report "ripple = 8" severity error;
    assert seen_6 and seen_4 report "transient states 6 and 4 expected" severity error;
    -- mod-10: count on to 9 then wrap to 0
    for k in 1 to 20 loop
      wait until rising_edge(CLK); wait for 1 ns;
      assert unsigned(Q_10) <= 9 report "mod10 must stay in 0..9" severity error;
    end loop;

    report "sequential_tb finished" severity note;
    stop <= true;
    wait;
  end process;
end architecture;
