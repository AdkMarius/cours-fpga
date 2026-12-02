-- Three equivalent descriptions of Y = not(A and B) or (B and not C)
library ieee;
use ieee.std_logic_1164.all;

-- Version 1: one concurrent assignment
entity Example is
  port (A, B, C : in  std_logic;
        Y       : out std_logic);   -- no ';' after the last port
end Example;

architecture archi1 of Example is
begin
  Y <= (not (A and B)) or (B and not C);
end archi1;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

-- Version 2: internal signals = internal wires
entity Example2 is
  port (A, B, C : in  std_logic;
        Y       : out std_logic);
end Example2;

architecture archi2 of Example2 is
  signal Y1, Y2 : std_logic;        -- declared BEFORE begin
begin
  Y1 <= not (A and B);
  Y2 <= B and not C;
  Y  <= Y1 or Y2;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

-- Version 3: same as version 2 but in a different order -> same circuit
entity Example3 is
  port (A, B, C : in  std_logic;
        Y       : out std_logic);
end Example3;

architecture archi3 of Example3 is
  signal Y1, Y2 : std_logic;
begin
  Y  <= Y1 or Y2;                   -- uses Y1, Y2 "before" they are written:
  Y1 <= not (A and B);              -- fine, concurrent statements have no order
  Y2 <= B and not C;
end architecture;
