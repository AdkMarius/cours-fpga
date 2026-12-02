/* VHDL-2008 features.
   Compile with:  vcom -2008 vhdl2008.vhd
   (this multi-line comment is itself a VHDL-2008 feature) */
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std_unsigned.all;   -- arithmetic directly on std_logic_vector

entity demo2008 is
  port (clk, rst : in  std_logic;
        A, B     : in  std_logic_vector(7 downto 0);
        sel      : in  std_logic;
        SUM      : out std_logic_vector(7 downto 0);
        Y        : out std_logic_vector(7 downto 0);
        Cnt      : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of demo2008 is
  signal count : std_logic_vector(3 downto 0);
begin
  SUM <= A + B;                      -- no unsigned() casts needed

  process (all)                      -- "all": every signal read is in the list
  begin
    if sel = '1' then
      Y <= A;
    else
      Y <= B;
    end if;
  end process;

  process (clk, rst)
  begin
    if rst = '1' then
      count <= (others => '0');
    elsif rising_edge(clk) then
      count <= count + 1;            -- std_logic_vector + integer
    end if;
  end process;
  Cnt <= count;                      -- (in VHDL-2008 an "out" port can also be read)
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std_unsigned.all;

entity demo2008_tb is
end entity;

architecture sim of demo2008_tb is
  signal clk, rst, sel : std_logic := '0';
  signal A, B, SUM, Y  : std_logic_vector(7 downto 0) := (others => '0');
  signal Cnt           : std_logic_vector(3 downto 0);
  signal stop          : boolean := false;
  -- richer bit-string literals
  constant C1 : std_logic_vector(11 downto 0) := 12UX"F";   -- zero-extended to 12 bits
  constant C2 : std_logic_vector(7 downto 0)  := 8SX"F";    -- sign-extended: "11111111"
  constant C3 : std_logic_vector(3 downto 0)  := B"1X0U";   -- 'X' and 'U' allowed
begin
  DUT : entity work.demo2008 port map (clk, rst, A, B, sel, SUM, Y, Cnt);

  clk <= not clk after 5 ns when not stop;

  process
  begin
    assert C1 = x"00F" report "12UX" severity error;
    assert C2 = x"FF"  report "8SX"  severity error;
    rst <= '1'; wait for 12 ns; rst <= '0';
    A <= x"0C"; B <= x"1E"; sel <= '1';
    wait for 1 ns;
    assert to_integer(SUM) = 42 report "numeric_std_unsigned +" severity error;
    assert Y = A report "process(all)" severity error;
    sel <= '0'; wait for 1 ns;
    assert Y = B report "process(all) reacts to sel" severity error;
    wait for 30 ns;
    assert to_integer(Cnt) > 0 report "counter" severity error;
    report "demo2008_tb finished" severity note;
    stop <= true;
    wait;
  end process;
end architecture;
