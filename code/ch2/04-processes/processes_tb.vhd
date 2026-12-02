library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity processes_tb is
end entity;

architecture RTL of processes_tb is
  -- combinational
  signal A, B, Y_ok, Y_latch : std_logic := '0';
  signal SEL                 : std_logic_vector(1 downto 0) := "00";
  signal F_alu               : std_logic;
  signal SELA, SELB, F_def   : std_logic := '0';
  -- sequential
  signal CLK, Reset, D       : std_logic := '0';
  signal Q1, Q2, R10, R11    : std_logic;
  signal stop                : boolean := false;
begin
  U_ok    : entity work.Example7(complete_if)   port map (A, B, Y_ok);
  U_latch : entity work.Example7(incomplete_if) port map (A, B, Y_latch);
  U_alu   : entity work.ALU2           port map (SEL, A, B, F_alu);
  U_def   : entity work.DefaultAssign  port map (SELA, SELB, A, B, F_def);
  U9      : entity work.Example9       port map (CLK, Reset, D, Q1, Q2);
  U10     : entity work.Example10      port map (CLK, A, B, R10);
  U11     : entity work.Example11      port map (CLK, A, B, R11);

  clock : process
  begin
    while not stop loop
      CLK <= '0'; wait for 5 ns;
      CLK <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  stimulus : process
    variable v : unsigned(3 downto 0);
  begin
    ---------------- combinational part (clock edges are irrelevant here)
    -- complete if: Y = A and not B
    A <= '1'; B <= '0'; wait for 1 ns;
    assert Y_ok = '1' and Y_latch = '1' report "Example7 B=0" severity error;
    B <= '1'; wait for 1 ns;
    assert Y_ok = '0'    report "complete_if should give 0" severity error;
    assert Y_latch = '1' report "latch should have KEPT 1"   severity error;
    A <= '0'; wait for 1 ns;
    assert Y_latch = '1' report "latch should still hold 1 while B=1" severity error;

    -- ALU: all 16 combinations
    for k in 0 to 15 loop
      v := to_unsigned(k, 4);
      SEL <= std_logic_vector(v(3 downto 2)); A <= v(1); B <= v(0);
      wait for 1 ns;
      case v(3 downto 2) is
        when "00"   => assert F_alu = (v(1) and v(0)) severity error;
        when "01"   => assert F_alu = (v(1) or  v(0)) severity error;
        when "10"   => assert F_alu = (v(1) xor v(0)) severity error;
        when others => assert F_alu = (v(1) nor v(0)) severity error;
      end case;
      -- default assignment: SELB has priority over SELA
      SELA <= v(3); SELB <= v(2);
      wait for 1 ns;
      if v(2) = '1' then    assert F_def = v(0) report "default: B"  severity error;
      elsif v(3) = '1' then assert F_def = v(1) report "default: A"  severity error;
      else                  assert F_def = '0'  report "default: 0"  severity error;
      end if;
    end loop;

    ---------------- sequential part: resets
    wait until falling_edge(CLK);
    D <= '1';
    wait until falling_edge(CLK);              -- one rising edge has passed
    assert Q1 = '1' and Q2 = '1' report "DFFs should hold 1" severity error;
    Reset <= '1'; wait for 1 ns;               -- between two clock edges
    assert Q1 = '0' report "async reset must act immediately" severity error;
    assert Q2 = '1' report "sync reset must wait for the edge" severity error;
    wait until falling_edge(CLK);
    assert Q2 = '0' report "sync reset after the edge" severity error;
    Reset <= '0';

    ---------------- Example10 vs Example11 (pipeline)
    A <= '0'; B <= '1';                        -- flush the chain with P=0
    for k in 1 to 3 loop wait until falling_edge(CLK); end loop;
    assert R10 = '1' and R11 = '1' report "chain should be flushed" severity error;
    A <= '1';                                  -- now A and B = 1
    wait until falling_edge(CLK);              -- edge 1: P=1
    assert R11 = '0' report "Example11: R = not P right after edge 1" severity error;
    assert R10 = '1' report "Example10: R must not change yet" severity error;
    wait until falling_edge(CLK);              -- edge 2: Q=1
    assert R10 = '1' report "Example10: R must not change yet" severity error;
    wait until falling_edge(CLK);              -- edge 3: R = not Q = 0
    assert R10 = '0' report "Example10: R changes after 3 edges" severity error;

    report "processes_tb finished" severity note;
    stop <= true;
    wait;
  end process;
end architecture;
