-- Hexadecimal digit -> 7-segment display of the DE1-SoC.
-- The segments are ACTIVE LOW: '0' lights the segment.
-- Bit order: Seg(0) = a, Seg(1) = b, ... Seg(6) = g, so the vectors
-- below read "gfedcba".
--
--        a
--      -----
--   f |     | b
--     |  g  |
--      -----
--   e |     | c
--     |     |
--      -----
--        d
library ieee;
use ieee.std_logic_1164.all;

entity seg7 is
  port (Digit : in  std_logic_vector(3 downto 0);
        Seg   : out std_logic_vector(6 downto 0));   -- to HEXn(6 downto 0)
end entity;

architecture RTL of seg7 is
begin
  with Digit select
    Seg <= "1000000" when "0000",   -- 0 : a b c d e f
           "1111001" when "0001",   -- 1 : b c
           "0100100" when "0010",   -- 2 : a b d e g
           "0110000" when "0011",   -- 3 : a b c d g
           "0011001" when "0100",   -- 4 : b c f g
           "0010010" when "0101",   -- 5 : a c d f g
           "0000010" when "0110",   -- 6 : a c d e f g
           "1111000" when "0111",   -- 7 : a b c
           "0000000" when "1000",   -- 8 : all
           "0010000" when "1001",   -- 9 : a b c d f g
           "0001000" when "1010",   -- A : a b c e f g
           "0000011" when "1011",   -- b : c d e f g
           "1000110" when "1100",   -- C : a d e f
           "0100001" when "1101",   -- d : b c d e g
           "0000110" when "1110",   -- E : a d e f g
           "0001110" when "1111",   -- F : a e f g
           "1111111" when others;   -- all off
end architecture;
