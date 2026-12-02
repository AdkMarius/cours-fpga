-- Simulation-only "playground": every assert below checks a claim of the
-- chapter 3 pages (literals, default values, comparisons, concatenation,
-- attributes, aggregates, qualified expressions, subtypes).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity types_demo_tb is
end entity;

architecture sim of types_demo_tb is
  -- literals
  signal i_a : integer := 1e6;
  signal i_b : integer := 1_000_000;
  signal m_bin : bit_vector(7 downto 0) := B"0000_1111";
  signal n_oct : bit_vector(8 downto 0) := O"017";
  signal o_hex : bit_vector(7 downto 0) := X"0F";
  -- default values
  type state is (state1, state2, state3, state4);
  signal s_default : state;
  signal u_default : std_logic;
  signal v_default : std_logic_vector(0 to 2);
  -- concatenation
  signal s1 : bit_vector(0 to 1) := "01";
  signal s2 : bit_vector(0 to 1) := "10";
  -- attributes
  signal A : std_logic_vector(7 downto 0) := "10110001";
  subtype SHORT is integer range 0 to 15;
  type MODE is (W, X, Y, Z);
  -- aggregates
  type BCD6 is array (5 downto 0) of std_logic_vector(3 downto 0);
begin
  process
    variable V   : BCD6;
    variable A4  : std_logic_vector(3 downto 0);
    variable s3  : bit_vector(0 to 3);
    variable p1, p2 : std_logic;
    variable N   : integer;
  begin
    -- literals: all written differently, same value
    assert i_a = i_b report "1e6 /= 1_000_000" severity error;
    assert m_bin = o_hex and n_oct(7 downto 0) = o_hex report "B/O/X literals" severity error;

    -- default value = leftmost value of the type
    assert s_default = state1 report "enum default" severity error;
    assert u_default = 'U' and v_default = "UUU" report "std_logic default" severity error;

    -- comparison of vectors is LEXICOGRAPHIC (left to right), not numeric!
    assert std_logic_vector'("000") < "001" severity error;
    assert std_logic_vector'("1000") < "111"
      report "lexicographic: 1000 < 111 is TRUE" severity error;
    assert unsigned'("1000") > "111"
      report "numeric with unsigned: 8 > 7" severity error;

    -- concatenation
    s3 := s1 & s2;
    assert s3 = "0110" report "concatenation" severity error;

    -- attributes of an array
    assert A'low = 0 and A'high = 7 and A'left = 7 and A'right = 0 severity error;
    assert A'length = 8 severity error;
    -- attributes of types
    assert SHORT'low = 0 and SHORT'high = 15 severity error;
    assert MODE'left = W and MODE'right = Z severity error;

    -- 'range: generic loop (parity of A, two ways)
    p1 := '0';
    for I in 0 to 7 loop p1 := p1 xor A(I); end loop;
    p2 := '0';
    for I in A'range loop p2 := p2 xor A(I); end loop;
    assert p1 = p2 and p1 = '0' report "'range loop" severity error;  -- 4 ones -> 0

    -- aggregates
    V := (others => "0000");
    assert V(5) = "0000" and V(0) = "0000" severity error;
    V := ("1001", "1000", others => "0000");          -- positional: V(5), V(4)
    assert V(5) = "1001" and V(4) = "1000" and V(3) = "0000" severity error;
    V := (3 => "0110", 1 => "1001", others => "0000"); -- named
    assert V(3) = "0110" and V(1) = "1001" and V(5) = "0000" severity error;
    A4 := (others => '1');
    assert A4 = "1111" severity error;

    -- qualified expressions: same bits, different meaning
    N := to_integer(unsigned'("1111"));
    assert N = 15 severity error;
    N := to_integer(signed'("1111"));
    assert N = -1 severity error;

    report "types_demo_tb finished" severity note;
    wait;
  end process;
end architecture;
