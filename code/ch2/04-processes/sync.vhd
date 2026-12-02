-- Synchronous processes: flip-flops, resets, register transfer
library ieee;
use ieee.std_logic_1164.all;

-- Example9: two D flip-flops on the rising edge
--   Q1: ASYNCHRONOUS reset (acts immediately)
--   Q2: SYNCHRONOUS reset  (acts only on a clock edge)
entity Example9 is
  port (CLK, Reset, D : in  std_logic;
        Q1, Q2        : out std_logic);
end Example9;

architecture behavioral9 of Example9 is
begin
  process (Reset, CLK)               -- reset IS in the list: async
  begin
    if (Reset = '1') then
      Q1 <= '0';
    elsif rising_edge(CLK) then
      Q1 <= D;
    end if;
  end process;

  process (CLK)                      -- only the clock: sync
  begin
    if rising_edge(CLK) then
      if (Reset = '1') then
        Q2 <= '0';
      else
        Q2 <= D;
      end if;
    end if;
  end process;
end behavioral9;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

-- Example10: 3 assignments in a clocked process = 3 flip-flops in a chain
entity Example10 is
  port (CLK, A, B : in  std_logic;
        R         : out std_logic);
end Example10;

architecture behavioral10 of Example10 is
  signal P, Q : std_logic;
begin
  process (CLK)
  begin
    if rising_edge(CLK) then
      P <= A and B;    -- flip-flop P
      Q <= P;          -- flip-flop Q gets the OLD value of P
      R <= not Q;      -- flip-flop R gets the OLD value of Q, inverted
    end if;
  end process;
end behavioral10;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

-- Example11: only P is registered; Q and R follow P immediately
entity Example11 is
  port (CLK, A, B : in  std_logic;
        R         : out std_logic);
end Example11;

architecture behavioral11 of Example11 is
  signal P, Q : std_logic;
begin
  Q <= P;              -- concurrent: just a wire
  R <= not Q;          -- concurrent: just an inverter

  process (CLK)
  begin
    if rising_edge(CLK) then
      P <= A and B;    -- the only flip-flop
    end if;
  end process;
end behavioral11;
