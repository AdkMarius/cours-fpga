-- Hazards (aléas) made visible in simulation with "after" gate delays.
-- These models are for SIMULATION ONLY ("after" is ignored by synthesis).

-------------------------------------------------------------------------------
-- 1) s = e AND (NOT e): should always be 0, but shows a short 1-pulse
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity simple_hazard is
  port (e : in std_logic; s : out std_logic);
end entity;

architecture delays of simple_hazard is
  signal x : std_logic;
begin
  x <= not e after 2 ns;           -- the inverter is slower than the wire
  s <= e and x after 2 ns;
end architecture;

-------------------------------------------------------------------------------
-- 2) F = a.b + (not a).c   with b = c = 1: F should stay 1 when a changes.
--    'minimal' : simplest form -> glitch to 0
--    'consensus': add the consensus term b.c -> no glitch
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity hazard_fix is
  port (a, b, c : in std_logic; F : out std_logic);
end entity;

architecture minimal of hazard_fix is
  signal na, x, y : std_logic;
begin
  na <= not a after 2 ns;
  x  <= a and b after 2 ns;
  y  <= na and c after 2 ns;
  F  <= x or y after 2 ns;
end architecture;

architecture consensus of hazard_fix is
  signal na, x, y, w : std_logic;
begin
  na <= not a after 2 ns;
  x  <= a and b after 2 ns;
  y  <= na and c after 2 ns;
  w  <= b and c after 2 ns;        -- redundant (consensus) term
  F  <= x or y or w after 2 ns;
end architecture;
