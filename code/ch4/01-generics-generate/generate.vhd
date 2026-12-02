-- The building block: a D flip-flop with asynchronous reset.
library ieee;
use ieee.std_logic_1164.all;

entity bascule3 is
  port (clk, reset, D : in  std_logic;
        Q             : out std_logic);
end entity;

architecture arch of bascule3 is
begin
  process (clk, reset)
  begin
    if reset = '1' then
      Q <= '0';
    elsif rising_edge(clk) then
      Q <= D;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

-- 4-bit register: "for ... generate" places 4 copies of bascule3
entity registre is
  port (reset, clk : in  std_logic;
        D_in       : in  std_logic_vector(1 to 4);
        D_out      : out std_logic_vector(1 to 4));
end entity;

architecture RTL of registre is
begin
  bascules : for i in 1 to 4 generate
    b : entity work.bascule3
      port map (clk => clk, reset => reset, D => D_in(i), Q => D_out(i));
  end generate bascules;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

-- Shift register with N_etages stages: "for generate" + "if generate" + generic
entity registre_decalage_generate is
  generic (N_etages : integer := 4);
  port (serial_in, reset, clk : in  std_logic;
        serial_out            : out std_logic);
end entity;

architecture RTL of registre_decalage_generate is
  signal Q : std_logic_vector(1 to N_etages);
begin
  bascules : for i in 1 to N_etages generate

    test1 : if i = 1 generate                         -- first stage
      b1 : entity work.bascule3
        port map (clk => clk, reset => reset, D => serial_in, Q => Q(1));
    end generate test1;

    test2 : if i > 1 and i < N_etages generate        -- middle stages
      b2 : entity work.bascule3
        port map (clk => clk, reset => reset, D => Q(i-1), Q => Q(i));
    end generate test2;

    test3 : if i = N_etages generate                  -- last stage
      b3 : entity work.bascule3
        port map (clk => clk, reset => reset, D => Q(i-1), Q => serial_out);
    end generate test3;

  end generate bascules;
end architecture;
