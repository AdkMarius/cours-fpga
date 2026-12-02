-- 2-to-1 multiplexer: the example used in Chapter 1 to show
-- the difference between the RTL circuit and the synthesized circuit.
library ieee;
use ieee.std_logic_1164.all;

entity mux2 is
  port (
    A   : in  std_logic;
    B   : in  std_logic;
    SEL : in  std_logic;
    Y   : out std_logic
  );
end entity mux2;

architecture RTL of mux2 is
begin
  -- Selected assignment: Y copies A when SEL = '0', otherwise B.
  with SEL select
    Y <= A when '0',
         B when others;
end architecture RTL;
