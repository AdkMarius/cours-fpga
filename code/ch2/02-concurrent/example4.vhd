-- Y = A when B = '0', not A when B = '1', '0' otherwise  (=> Y = A xor B)
library ieee;
use ieee.std_logic_1164.all;

entity Example4 is
  port (A, B : in  std_logic;
        Y    : out std_logic);
end Example4;

architecture archi4 of Example4 is          -- conditional assignment
begin
  Y <= A when (B = '0') else
       (not A) when (B = '1') else
       '0';
end architecture;

architecture archi6 of Example4 is          -- selected assignment
begin
  with B select
    Y <= A       when '0',
         (not A) when '1',
         '0'     when others;
end architecture;
