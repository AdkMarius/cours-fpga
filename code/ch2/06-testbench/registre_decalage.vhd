-- 4-stage shift register written 3 ways: explicit, for loop, while loop.
library ieee;
use ieee.std_logic_1164.all;

entity registre_decalage is
  port (serial_in, rst, clk : in  std_logic;
        serial_out          : out std_logic);
end entity;

-- 1) Explicit: one line per flip-flop
architecture RTL of registre_decalage is
  signal Q1, Q2, Q3 : std_logic;
begin
  process (rst, clk)
  begin
    if rst = '1' then
      serial_out <= '0'; Q1 <= '0'; Q2 <= '0'; Q3 <= '0';
    elsif rising_edge(clk) then
      serial_out <= Q3;
      Q3 <= Q2;
      Q2 <= Q1;
      Q1 <= serial_in;
    end if;
  end process;
end architecture;

-- 2) for loop + constant N: change N to get any length
architecture RTL_for of registre_decalage is
  constant N : integer := 4;
  signal Q : std_logic_vector(N-1 downto 1);
begin
  process (rst, clk)
  begin
    if rst = '1' then
      serial_out <= '0';
      for i in 1 to N-1 loop
        Q(i) <= '0';
      end loop;
    elsif rising_edge(clk) then
      serial_out <= Q(N-1);
      for i in N-2 downto 1 loop
        Q(i+1) <= Q(i);
      end loop;
      Q(1) <= serial_in;
    end if;
  end process;
end architecture;

-- 3) while loop: needs a VARIABLE counter (updated immediately)
architecture RTL_while of registre_decalage is
  signal Q : std_logic_vector(3 downto 1);
begin
  process (rst, clk)
    variable i : integer;
  begin
    if rst = '1' then
      serial_out <= '0';
      i := 1;
      while i <= 3 loop
        Q(i) <= '0';
        i := i + 1;
      end loop;
    elsif rising_edge(clk) then
      serial_out <= Q(3);
      i := 2;
      while i >= 1 loop
        Q(i+1) <= Q(i);
        i := i - 1;
      end loop;
      Q(1) <= serial_in;
    end if;
  end process;
end architecture;
