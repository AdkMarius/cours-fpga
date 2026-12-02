-- "Half adder" built only from NAND gates (structural description).
--   S = X xor Y   (sum)      C = S3 = X nand Y  (= NOT carry; a true carry
--   would need one more NAND used as an inverter: C <= S3 nand S3)
library ieee;
use ieee.std_logic_1164.all;

entity HALFADDER is
  port (X, Y : in  std_logic;
        C, S : out std_logic);
end HALFADDER;

architecture ARCHI2 of HALFADDER is
  signal S1, S2, S3 : std_logic;     -- internal wires between the gates
begin
  -- "(ARCHI)" picks the architecture; needed only if the entity has several
  NANDA : entity work.NAND_GATE(ARCHI) port map (A => X,  B => Y,  Y => S3);
  NANDB : entity work.NAND_GATE port map (B => S3, A => X,  Y => S1); -- by name: order free
  NANDC : entity work.NAND_GATE port map (Y => S2, A => S3, B => Y);  -- by name
  NANDD : entity work.NAND_GATE port map (S1, S2, S);                 -- by position: A, B, Y
  C <= S3;   -- careful: S3 = X nand Y, i.e. the INVERTED carry (see the page)
end ARCHI2;
