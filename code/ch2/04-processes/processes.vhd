-- Combinational processes: if (complete / incomplete), case, default assignment
library ieee;
use ieee.std_logic_1164.all;

-- Example7: Y = A when B = '0', else '0'  ->  Y = A and not B
entity Example7 is
  port (A, B : in  std_logic;
        Y    : out std_logic);
end Example7;

-- GOOD: every case assigns Y -> pure combinational logic (an AND gate)
architecture complete_if of Example7 is
begin
  process (A, B)                 -- every signal READ is in the list
  begin
    if (B = '0') then Y <= A;
    else Y <= '0';
    end if;
  end process;
end architecture;

-- BAD: when B = '1' nothing is assigned -> Y must REMEMBER -> latch!
architecture incomplete_if of Example7 is
begin
  process (A, B)
  begin
    if (B = '0') then Y <= A;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

-- Small ALU with case: SEL chooses the operation
entity ALU2 is
  port (SEL  : in  std_logic_vector(1 downto 0);
        A, B : in  std_logic;
        F    : out std_logic);
end entity;

architecture behavioral of ALU2 is
begin
  process (SEL, A, B)
  begin
    case SEL is
      when "00"   => F <= A and B;
      when "01"   => F <= A or B;
      when "10"   => F <= A xor B;
      when others => F <= A nor B;   -- covers "11" and 'U','X','Z'...
    end case;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

-- Default assignment: F gets '0' first, later ifs may override it
entity DefaultAssign is
  port (SELA, SELB, A, B : in  std_logic;
        F                : out std_logic);
end entity;

architecture behavioral of DefaultAssign is
begin
  process (SELA, SELB, A, B)
  begin
    F <= '0';                         -- default: no latch possible
    if SELA = '1' then F <= A; end if;  -- overrides the default
    if SELB = '1' then F <= B; end if;  -- overrides again (priority to SELB)
  end process;
end architecture;
