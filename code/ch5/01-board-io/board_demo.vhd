-- First design for the DE1-SoC board: uses switches, keys, LEDs and two
-- 7-segment displays. Port names match the board's pin table names, so the
-- pin assignments can be imported directly.
--   * LEDR      : copy of the switches SW
--   * HEX0      : SW(3 downto 0) in hexadecimal
--   * HEX1      : number of presses on KEY(0), modulo 16
--   * KEY(1)    : reset
-- KEYs are wired in pull-up: '1' when released, '0' when pressed.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity board_demo is
  port (CLOCK_50 : in  std_logic;                       -- 50 MHz oscillator
        KEY      : in  std_logic_vector(3 downto 0);    -- push buttons, active low
        SW       : in  std_logic_vector(9 downto 0);    -- slide switches
        LEDR     : out std_logic_vector(9 downto 0);    -- red LEDs, active high
        HEX0     : out std_logic_vector(6 downto 0);    -- 7-seg, active low
        HEX1     : out std_logic_vector(6 downto 0));
end entity;

architecture RTL of board_demo is
  signal Reset              : std_logic;
  signal Key_meta, Key_sync : std_logic;    -- 2-flip-flop synchronizer
  signal Key_prev           : std_logic;    -- for the edge detector
  signal Count              : unsigned(3 downto 0);
begin
  Reset <= not KEY(1);                      -- pressed = '0' -> Reset = '1'
  LEDR  <= SW;                              -- switches -> LEDs, purely combinational

  -- Count the presses on KEY(0): synchronize, then detect the falling edge
  -- (released '1' -> pressed '0').
  process (CLOCK_50, Reset)
  begin
    if Reset = '1' then
      Key_meta <= '1';
      Key_sync <= '1';
      Key_prev <= '1';
      Count    <= (others => '0');
    elsif rising_edge(CLOCK_50) then
      Key_meta <= KEY(0);
      Key_sync <= Key_meta;
      Key_prev <= Key_sync;
      if Key_prev = '1' and Key_sync = '0' then   -- one clock pulse per press
        Count <= Count + 1;
      end if;
    end if;
  end process;

  D0 : entity work.seg7 port map (Digit => SW(3 downto 0),           Seg => HEX0);
  D1 : entity work.seg7 port map (Digit => std_logic_vector(Count),  Seg => HEX1);
end architecture;
