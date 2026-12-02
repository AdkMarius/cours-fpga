-- Classic combinational circuits of chapter 0.

-------------------------------------------------------------------------------
-- XOR built only from NAND gates (4 gates: the "clever" version)
--   F = NAND( NAND(x, NAND(x,y)), NAND(y, NAND(x,y)) )
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity xor_nand is
  port (x, y : in  std_logic;
        F    : out std_logic);
end entity;

architecture four_nands of xor_nand is
  signal n1, n2, n3 : std_logic;
begin
  n1 <= x nand y;
  n2 <= x nand n1;
  n3 <= y nand n1;
  F  <= n2 nand n3;
end architecture;

-------------------------------------------------------------------------------
-- A 4-to-1 multiplexer used as a FUNCTION GENERATOR:
--   F = x.y.(not z) + (not x).(not y).z + y.z     with S1 = z, S0 = y
--   D0 (z=0,y=0) = 0, D1 (z=0,y=1) = x, D2 (z=1,y=0) = not x, D3 (z=1,y=1) = 1
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity mux_function is
  port (x, y, z : in  std_logic;
        F       : out std_logic);
end entity;

architecture rtl of mux_function is
  signal sel : std_logic_vector(1 downto 0);
begin
  sel <= z & y;
  with sel select
    F <= '0'     when "00",
         x       when "01",
         not x   when "10",
         '1'     when others;
end architecture;

-------------------------------------------------------------------------------
-- Priority encoder 4 -> 2: E3 has the highest priority
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity priority_encoder is
  port (E : in  std_logic_vector(3 downto 0);
        A : out std_logic_vector(1 downto 0));
end entity;

architecture rtl of priority_encoder is
begin
  A <= "11" when E(3) = '1' else
       "10" when E(2) = '1' else
       "01" when E(1) = '1' else
       "00";
end architecture;

-------------------------------------------------------------------------------
-- 3 -> 8 decoder / demultiplexer: output number "addr" copies the input E
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder3to8 is
  port (E    : in  std_logic;
        addr : in  std_logic_vector(2 downto 0);
        Y    : out std_logic_vector(7 downto 0));
end entity;

architecture rtl of decoder3to8 is
begin
  process (E, addr)
  begin
    Y <= (others => '0');
    Y(to_integer(unsigned(addr))) <= E;
  end process;
end architecture;

-------------------------------------------------------------------------------
-- Binary <-> Gray code (adjacent code: consecutive values differ by 1 bit)
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity gray_code is
  port (B     : in  std_logic_vector(3 downto 0);
        G     : out std_logic_vector(3 downto 0);
        B_back: out std_logic_vector(3 downto 0));
end entity;

architecture rtl of gray_code is
  signal g_int : std_logic_vector(3 downto 0);
begin
  -- binary -> Gray : g(i) = b(i+1) xor b(i), MSB unchanged
  g_int <= B(3) & (B(3 downto 1) xor B(2 downto 0));
  G <= g_int;
  -- Gray -> binary : b(i) = g(3) xor g(2) xor ... xor g(i)
  process (g_int)
    variable b : std_logic_vector(3 downto 0);
  begin
    b(3) := g_int(3);
    for i in 2 downto 0 loop
      b(i) := b(i+1) xor g_int(i);
    end loop;
    B_back <= b;
  end process;
end architecture;
