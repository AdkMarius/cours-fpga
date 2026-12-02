-- 4-to-1 multiplexer: conditional and selected versions.
library ieee;
use ieee.std_logic_1164.all;

entity MUX41 is
  port (
    I   : in  std_logic_vector(3 downto 0);
    SEL : in  std_logic_vector(1 downto 0);
    Y   : out std_logic);
end MUX41;

-- Conditional: ends with a plain "else" -> every case covered, no latch
architecture CONDITIONAL of MUX41 is
begin
  Y <= I(0) when (SEL = "00") else
       I(1) when (SEL = "01") else
       I(2) when (SEL = "10") else
       I(3);
end architecture;

-- Selected: "when others" covers "11" AND the 7 other std_logic values
architecture SELECTIVE of MUX41 is
begin
  with SEL select
    Y <= I(0) when "00",
         I(1) when "01",
         I(2) when "10",
         I(3) when others;
end architecture;
