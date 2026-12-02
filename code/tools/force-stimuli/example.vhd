-- 3-input example used to show how to simulate WITHOUT a testbench,
-- by forcing the inputs from ModelSim (force.do): Y = not A or not B or not C
library ieee;
use ieee.std_logic_1164.all;

entity example is
  port (A, B, C : in  std_logic;
        Y       : out std_logic);
end entity;

architecture RTL of example is
begin
  Y <= not A or not B or not C;
end architecture;
