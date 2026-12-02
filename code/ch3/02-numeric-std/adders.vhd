-- Exercises 1 to 4: arithmetic with numeric_std conversions.
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;            -- needed for unsigned/signed and "+"

-- Exercise 1: std_logic_vector + std_logic_vector
entity ADDER is
  port (A, B : in  STD_LOGIC_VECTOR(7 downto 0);
        SUM  : out STD_LOGIC_VECTOR(7 downto 0));
end entity;

architecture A1 of ADDER is          -- unsigned interpretation
begin
  SUM <= std_logic_vector(unsigned(A) + unsigned(B));
end architecture;

architecture A1_signed of ADDER is   -- signed interpretation (same bits!)
begin
  SUM <= std_logic_vector(signed(A) + signed(B));
end architecture;

-------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

-- Exercise 2: integer + integer -> std_logic_vector
entity ADDER2 is
  port (A, B : in  integer;
        SUM  : out STD_LOGIC_VECTOR(7 downto 0));
end entity;

architecture A2 of ADDER2 is         -- possibility 1: convert, then add
begin
  SUM <= std_logic_vector(to_unsigned(A, 8) + to_unsigned(B, 8));
end architecture;

architecture A2_bis of ADDER2 is     -- possibility 2: add integers, then convert
begin
  SUM <= std_logic_vector(to_unsigned(A + B, 8));
end architecture;

-------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

-- Exercise 3: three different types
entity ADDER3 is
  port (A   : in  STD_LOGIC_VECTOR(7 downto 0);
        B   : in  INTEGER;
        C   : in  SIGNED(7 downto 0);
        SUM : out STD_LOGIC_VECTOR(7 downto 0));
end entity;

architecture BEHAVIOUR of ADDER3 is        -- everything in SIGNED
begin
  SUM <= std_logic_vector(signed(A) + to_signed(B, 8) + C);
end architecture;

architecture BEHAVIOUR_int of ADDER3 is    -- everything in INTEGER
begin
  SUM <= std_logic_vector(to_signed(to_integer(signed(A)) + B + to_integer(C), 8));
end architecture;

architecture BEHAVIOUR_mixed of ADDER3 is  -- SIGNED + INTEGER is allowed directly
begin
  SUM <= std_logic_vector(signed(A) + B + C);
end architecture;

-------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

-- Exercise 4: 8-to-1 multiplexer; vector indexes are INTEGERs
entity Mux8to1 is
  port (Address : in  STD_LOGIC_VECTOR(2 downto 0);
        IP      : in  STD_LOGIC_VECTOR(7 downto 0);
        OP      : out STD_LOGIC);
end entity;

architecture BEHAVIOUR of Mux8to1 is
begin
  OP <= IP(to_integer(unsigned(Address)));
end architecture;
