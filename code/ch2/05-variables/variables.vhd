-- Variables vs signals
library ieee;
use ieee.std_logic_1164.all;

-- With a VARIABLE: V is updated immediately -> F = not((A and B) or C)
entity Example_Variable is
  port (A, B, C : in  std_logic;
        F       : out std_logic);
end entity;

architecture behavioral of Example_Variable is
begin
  process (A, B, C)
    variable V : std_logic;   -- variables are declared INSIDE the process
  begin
    V := A and B;             -- V updated now
    V := V or C;              -- uses the new V
    F <= not V;
  end process;
end behavioral;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

-- Odd parity with a variable inside a loop:
-- s = '1' when a contains an EVEN number of '1' (so that a & s has an odd count)
entity parite is
  port (a : in  std_logic_vector(0 to 3);
        s : out std_logic);
end entity;

architecture behaviour of parite is
begin
  process (a)
    variable parite : std_logic;
  begin
    parite := '1';
    for i in 0 to 3 loop
      if a(i) = '1' then
        parite := not parite;   -- flips at each '1', visible at the next turn
      end if;
    end loop;
    s <= parite;
  end process;
end architecture;
