-- Testbench: checks the 7-segment patterns, the LEDs and the key counter.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity board_demo_tb is
end entity;

architecture RTL of board_demo_tb is
  signal CLOCK_50   : std_logic := '0';
  signal KEY        : std_logic_vector(3 downto 0) := "1111";   -- all released
  signal SW         : std_logic_vector(9 downto 0) := (others => '0');
  signal LEDR       : std_logic_vector(9 downto 0);
  signal HEX0, HEX1 : std_logic_vector(6 downto 0);
  signal Done       : boolean := false;

  -- Reference patterns, written independently from the decoder ("gfedcba", active low)
  type PatTable is array (0 to 15) of std_logic_vector(6 downto 0);
  constant PAT : PatTable := (
    "1000000", "1111001", "0100100", "0110000", "0011001", "0010010", "0000010", "1111000",
    "0000000", "0010000", "0001000", "0000011", "1000110", "0100001", "0000110", "0001110");
begin
  CLOCK_50 <= not CLOCK_50 after 10 ns when not Done else '0';   -- 50 MHz

  DUT : entity work.board_demo port map (CLOCK_50, KEY, SW, LEDR, HEX0, HEX1);

  stim : process
    procedure press_key0 is
    begin
      KEY(0) <= '0';  wait for 200 ns;      -- pressed
      KEY(0) <= '1';  wait for 200 ns;      -- released
    end procedure;
  begin
    -- reset with KEY(1)
    KEY(1) <= '0';  wait for 100 ns;
    KEY(1) <= '1';  wait for 100 ns;
    assert HEX1 = PAT(0) report "counter must start at 0" severity error;

    -- every switch value on HEX0, and LEDR = SW
    for v in 0 to 15 loop
      SW <= "10100" & '0' & std_logic_vector(to_unsigned(v, 4));
      wait for 20 ns;
      assert HEX0 = PAT(v) report "wrong 7-segment pattern for " & integer'image(v) severity error;
      assert LEDR = SW     report "LEDR must copy SW" severity error;
    end loop;

    -- 3 presses on KEY(0) -> HEX1 shows 3
    for i in 1 to 3 loop
      press_key0;
    end loop;
    assert HEX1 = PAT(3) report "expected 3 presses" severity error;

    report "board_demo_tb finished";
    Done <= true;
    wait;
  end process;
end architecture;
