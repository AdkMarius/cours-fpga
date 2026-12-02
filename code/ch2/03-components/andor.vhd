-- ANDOR: F = (A and B) or C, then LOGIC = two ANDOR chained.
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity ANDOR is
  port (A, B, C : in  std_logic;
        F       : out std_logic);
end entity;

architecture dataflow of ANDOR is
begin
  F <= (A and B) or C;
end architecture;

-------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity LOGIC is
  port (J, K, L, M, N : in  std_logic;
        P, Q          : out std_logic);
end entity LOGIC;

architecture STRUCT of LOGIC is
  signal S : std_logic;   -- wire between the two ANDOR blocks
begin
  ANDOR1 : entity work.ANDOR port map (J, K, L, S);   -- S = (J and K) or L
  ANDOR2 : entity work.ANDOR port map (S, M, N, Q);   -- Q = (S and M) or N
  P <= S;   -- an "out" port cannot be read, so we go through signal S
end architecture;
