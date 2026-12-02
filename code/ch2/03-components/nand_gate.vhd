library ieee;
use ieee.std_logic_1164.all;

entity NAND_GATE is
  port (A, B : in  std_logic;
        Y    : out std_logic);
end NAND_GATE;

architecture ARCHI of NAND_GATE is
begin
  Y <= A nand B;
end ARCHI;
