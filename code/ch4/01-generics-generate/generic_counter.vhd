-- Generic N-bit counter, and a top level that instantiates it twice (4 and 6 bits).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity generic_COUNTER is
  generic (N : integer := 8);                    -- default value: 8 bits
  port (CLK, RST : in  std_logic;
        Q        : out std_logic_vector(N-1 downto 0));
end entity;

architecture RTL of generic_COUNTER is
  signal CNT : unsigned(N-1 downto 0);
begin
  process (CLK, RST)
  begin
    if RST = '1' then
      CNT <= (others => '0');                    -- works for any N
    elsif rising_edge(CLK) then
      CNT <= CNT + 1;
    end if;
  end process;
  Q <= std_logic_vector(CNT);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity counters is
  port (CLK, RST : in  std_logic;
        Count4   : out std_logic_vector(3 downto 0);
        Count6   : out std_logic_vector(5 downto 0));
end entity;

architecture arch of counters is
begin
  -- association by position
  U1 : entity work.generic_COUNTER generic map (4)
    port map (CLK, RST, Count4);
  -- association by name
  U2 : entity work.generic_COUNTER generic map (N => 6)
    port map (CLK => CLK, RST => RST, Q => Count6);
end architecture;
