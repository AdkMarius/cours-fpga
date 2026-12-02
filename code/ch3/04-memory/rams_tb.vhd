library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rams_tb is
end entity;

architecture RTL of rams_tb is
  signal clk                 : std_logic := '0';
  signal stop                : boolean := false;
  -- dual port
  signal Wr, Rd              : std_logic := '0';
  signal AddrWr, AddrRd      : std_logic_vector(3 downto 0) := (others => '0');
  signal DataWr, DataRd      : std_logic_vector(7 downto 0) := (others => '0');
  -- single port
  signal Wr2, Rd2            : std_logic := '0';
  signal Address             : std_logic_vector(3 downto 0) := (others => '0');
  signal Data                : std_logic_vector(7 downto 0);
begin
  U1 : entity work.DualPortRam  port map (clk, Wr, Rd, AddrWr, AddrRd, DataWr, DataRd);
  U2 : entity work.SinglePortRam port map (clk, Address, Data, Wr2, Rd2);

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
    ---------------- dual-port: write address k with value 10*k, then read back
    for k in 0 to 15 loop
      wait until falling_edge(clk);
      Wr <= '1'; AddrWr <= std_logic_vector(to_unsigned(k, 4));
      DataWr <= std_logic_vector(to_unsigned(10 * k, 8));
    end loop;
    wait until falling_edge(clk);
    Wr <= '0';
    for k in 0 to 15 loop
      Rd <= '1'; AddrRd <= std_logic_vector(to_unsigned(k, 4));
      wait until falling_edge(clk);       -- read happens on the rising edge
      assert unsigned(DataRd) = 10 * k
        report "DualPortRam read " & integer'image(k) severity error;
    end loop;
    Rd <= '0';

    ---------------- single-port: the testbench drives Data only when writing
    for k in 0 to 3 loop
      wait until falling_edge(clk);
      Wr2 <= '1'; Rd2 <= '0';
      Address <= std_logic_vector(to_unsigned(k, 4));
      Data <= std_logic_vector(to_unsigned(k + 100, 8));
    end loop;
    wait until falling_edge(clk);
    Wr2 <= '0';
    Data <= (others => 'Z');              -- release the bus, otherwise conflict (X)!
    for k in 0 to 3 loop
      Rd2 <= '1';
      Address <= std_logic_vector(to_unsigned(k, 4));
      wait until falling_edge(clk);
      assert unsigned(Data) = k + 100
        report "SinglePortRam read " & integer'image(k) severity error;
    end loop;
    Rd2 <= '0';
    wait for 1 ns;
    assert Data = "ZZZZZZZZ" report "bus must be released when not reading" severity error;

    report "rams_tb finished" severity note;
    stop <= true;
    wait;
  end process;
end architecture;
