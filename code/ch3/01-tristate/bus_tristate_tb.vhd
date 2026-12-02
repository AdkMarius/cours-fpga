-- Reproduces the 13-row bus table of page 3.2, including the 'X' conflicts.
library ieee;
use ieee.std_logic_1164.all;

entity bus_tristate_tb is
end entity;

architecture RTL of bus_tristate_tb is
  signal ENB1, ENB2, D1, D2, BUSS : std_logic := '0';

  type row_t is record
    e1, e2, d1, d2, expected : std_logic;
  end record;
  type table_t is array (natural range <>) of row_t;
  constant TABLE : table_t := (
    ('0', '0', '0', '0', 'Z'),
    ('0', '1', '0', '0', '0'), ('0', '1', '0', '1', '1'),
    ('0', '1', '1', '0', '0'), ('0', '1', '1', '1', '1'),
    ('1', '0', '0', '0', '0'), ('1', '0', '0', '1', '0'),
    ('1', '0', '1', '0', '1'), ('1', '0', '1', '1', '1'),
    ('1', '1', '0', '0', '0'),
    ('1', '1', '0', '1', 'X'),   -- conflict: one driver says 0, the other 1
    ('1', '1', '1', '0', 'X'),   -- conflict
    ('1', '1', '1', '1', '1'));
begin
  UUT : entity work.bus_tristate port map (ENB1, ENB2, D1, D2, BUSS);

  stimulus : process
  begin
    for i in TABLE'range loop
      ENB1 <= TABLE(i).e1; ENB2 <= TABLE(i).e2;
      D1   <= TABLE(i).d1; D2   <= TABLE(i).d2;
      wait for 10 ns;
      assert BUSS = TABLE(i).expected
        report "row " & integer'image(i) & ": BUSS = " & std_logic'image(BUSS)
        severity error;
    end loop;
    report "bus_tristate_tb finished" severity note;
    wait;
  end process;
end architecture;
