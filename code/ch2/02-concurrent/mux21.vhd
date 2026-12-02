-- 2-to-1 multiplexer written 3 ways (one entity, three architectures).
library ieee;
use ieee.std_logic_1164.all;

entity MUX21 is
  port (A, B, SEL : in  std_logic;
        Y         : out std_logic);
end entity;

-- 1) From the truth table / Karnaugh map: Y = (not SEL and A) or (SEL and B)
architecture TRUTH_TABLE of MUX21 is
begin
  Y <= (not (SEL) and A) or (SEL and B);
end architecture;

-- 2) Conditional assignment (when ... else)
architecture CONDITIONAL of MUX21 is
begin
  Y <= A when (SEL = '0') else B;
end architecture;

-- 3) Selected assignment (with ... select)
architecture SELECTIVE of MUX21 is
begin
  with SEL select
    Y <= A when '0',
         B when others;
end architecture;
