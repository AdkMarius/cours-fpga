-- Memories described with an array type.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Example 1: dual-port RAM (one write port, one read port), 16 x 8 bits
entity DualPortRam is
  port (Clock, Wr, Rd   : in  std_logic;
        AddrWr, AddrRd  : in  std_logic_vector(3 downto 0);
        DataWr          : in  std_logic_vector(7 downto 0);
        DataRd          : out std_logic_vector(7 downto 0));
end entity;

architecture modele of DualPortRam is
  type RamType is array (0 to 15) of std_logic_vector(7 downto 0);
  signal RAM : RamType;
begin
  process (Clock)
  begin
    if rising_edge(Clock) then
      if Wr = '1' then
        RAM(to_integer(unsigned(AddrWr))) <= DataWr;
      end if;
      if Rd = '1' then
        DataRd <= RAM(to_integer(unsigned(AddrRd)));
      end if;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Example 2: single-port RAM: ONE bidirectional data bus (inout)
entity SinglePortRam is
  port (clk     : in    std_logic;
        Address : in    std_logic_vector(3 downto 0);
        Data    : inout std_logic_vector(7 downto 0);
        Wr, Rd  : in    std_logic);
end entity;

architecture Behaviour of SinglePortRam is
  type RamType is array (0 to 15) of std_logic_vector(7 downto 0);
  signal RAM      : RamType;
  signal data_out : std_logic_vector(7 downto 0) := (others => 'Z');
begin
  -- tri-state buffer: drive Data only when reading
  Data <= data_out when (Rd = '1' and Wr = '0') else (others => 'Z');

  process (clk)
  begin
    if rising_edge(clk) then
      if (Wr = '1') then
        RAM(to_integer(unsigned(Address))) <= Data;
      elsif (Rd = '1') then
        data_out <= RAM(to_integer(unsigned(Address)));
      end if;
    end if;
  end process;
end architecture;
