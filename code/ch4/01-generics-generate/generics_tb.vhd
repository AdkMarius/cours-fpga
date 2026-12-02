library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity generics_tb is
end entity;

architecture RTL of generics_tb is
  signal clk, rst         : std_logic := '0';
  signal stop             : boolean := false;
  signal Count4           : std_logic_vector(3 downto 0);
  signal Count6           : std_logic_vector(5 downto 0);
  signal D_in, D_out      : std_logic_vector(1 to 4) := "0000";
  signal s_in, s_out4, s_out6 : std_logic := '0';
begin
  U_cnt : entity work.counters port map (clk, rst, Count4, Count6);
  U_reg : entity work.registre port map (rst, clk, D_in, D_out);
  U_sh4 : entity work.registre_decalage_generate                    -- default: 4 stages
    port map (serial_in => s_in, reset => rst, clk => clk, serial_out => s_out4);
  U_sh6 : entity work.registre_decalage_generate generic map (N_etages => 6)
    port map (serial_in => s_in, reset => rst, clk => clk, serial_out => s_out6);

  clock : process
  begin
    while not stop loop
      clk <= '0'; wait for 5 ns;
      clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  stimulus : process
  begin
    rst <= '1'; wait for 12 ns; rst <= '0';
    wait until falling_edge(clk);

    -- counters: 1 rising edge has passed since reset (at 15 ns), then 20 more
    -- -> 21 edges: 4-bit = 21 mod 16 = 5, 6-bit = 21
    for k in 1 to 20 loop wait until falling_edge(clk); end loop;
    assert unsigned(Count4) = 5  report "Count4 should wrap to 5" severity error;
    assert unsigned(Count6) = 21 report "Count6 should be 21"    severity error;

    -- register: D_out follows D_in one edge later
    D_in <= "1011";
    wait until falling_edge(clk);
    assert D_out = "1011" report "registre" severity error;

    -- shift registers: a single '1' pulse comes out after 4 / 6 edges
    s_in <= '1';
    wait until falling_edge(clk);
    s_in <= '0';
    for k in 2 to 4 loop
      assert s_out4 = '0' report "4-stage: too early" severity error;
      wait until falling_edge(clk);
    end loop;
    assert s_out4 = '1' report "4-stage: pulse after 4 edges" severity error;
    wait until falling_edge(clk);                -- edge 5
    wait until falling_edge(clk);                -- edge 6
    assert s_out6 = '1' report "6-stage: pulse after 6 edges" severity error;

    report "generics_tb finished" severity note;
    stop <= true;
    wait;
  end process;
end architecture;
