-- State machines: Moore, Mealy, synchronised outputs, outputs with a counter.
-- All share the same states Idle -> Go1 -> Go2 -> Idle.

-------------------------------------------------------------------------------
-- 1) Moore: outputs depend ONLY on the current state (2 processes)
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity MOORE_FSM is
  port (Reset, Clk, Start : in  std_logic;
        F, G              : out std_logic);
end entity;

architecture ARCH of MOORE_FSM is
  type StateType is (Idle, Go1, Go2);
  signal State : StateType;
begin
  next_state : process (Clk, Reset)        -- sequential: the state register
  begin
    if Reset = '1' then
      State <= Idle;
    elsif rising_edge(Clk) then
      case State is
        when Idle =>
          if Start = '1' then
            State <= Go1;
          end if;
        when Go1 =>
          State <= Go2;                     -- unconditional transition
        when Go2 =>
          State <= Idle;
      end case;
    end if;
  end process;

  output : process (State)                  -- combinational: outputs from state
  begin
    F <= '0';
    G <= '0';
    if State = Go1 then
      F <= '1';
    elsif State = Go2 then
      G <= '1';
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
-- 2) Mealy: outputs depend on the current state AND the inputs
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity MEALY_FSM is
  port (Reset, Clk, Start : in  std_logic;
        F, G              : out std_logic);
end entity;

architecture ARCH of MEALY_FSM is
  type StateType is (Idle, Go1, Go2);
  signal State : StateType;
begin
  next_state : process (Clk, Reset)
  begin
    if Reset = '1' then
      State <= Idle;
    elsif rising_edge(Clk) then
      case State is
        when Idle =>
          if Start = '1' then
            State <= Go1;
          end if;
        when Go1 =>
          State <= Go2;
        when Go2 =>
          State <= Idle;
      end case;
    end if;
  end process;

  output : process (State, Start)           -- Start is read -> in the list
  begin
    F <= '0';
    G <= '0';
    if State = Idle and Start = '1' then    -- output on the TRANSITION Idle->Go1
      F <= '1';
    elsif State = Go1 then                  -- output on the transition Go1->Go2
      G <= '1';
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
-- 3) Synchronised outputs (the style used in this course): ONE process,
--    outputs are registers that change on the same edge as the state.
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity MOORE_FSM_SO is
  port (Reset, Clk, Start : in  std_logic;
        F, G              : out std_logic);
end entity;

architecture ARCH of MOORE_FSM_SO is
  type StateType is (Idle, Go1, Go2);
  signal State : StateType;
begin
  process (Clk, Reset)
  begin
    if Reset = '1' then
      State <= Idle;
      G <= '0';                              -- outputs initialised at reset
      F <= '0';
    elsif rising_edge(Clk) then
      case State is
        when Idle =>
          if Start = '1' then
            State <= Go1;
            F <= '1';                        -- value of the DESTINATION state
          end if;
        when Go1 =>
          State <= Go2;
          G <= '1';
          F <= '0';
        when Go2 =>
          State <= Idle;
          G <= '0';                          -- only what CHANGES is written
      end case;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
-- 4a) Output with a counter, VARIABLE version (Go1 lasts 10 clock cycles)
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MOORE_FSM_SO2 is
  port (Reset, Clk, Start : in  std_logic;
        S                 : out std_logic);
end entity;

architecture ARCH of MOORE_FSM_SO2 is
  type StateType is (Idle, Go1, Go2);
  signal State : StateType;
begin
  process (Clk, Reset)
    variable cnt : integer range 0 to 10;
  begin
    if Reset = '1' then
      State <= Idle;
      S <= '0';
      cnt := 0;
    elsif rising_edge(Clk) then
      case State is
        when Idle =>
          if Start = '1' then
            State <= Go1;
          end if;
        when Go1 =>
          cnt := cnt + 1;                    -- variable: new value used now
          if (cnt = 10) then
            State <= Go2;
            S <= '1';
          end if;
        when Go2 =>
          State <= Idle;
          S <= '0';
          cnt := 0;
      end case;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
-- 4b) Same machine, SIGNAL version: the test must be cnt = 9 !
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MEALY_FSM_SO3 is
  port (Reset, Clk, Start : in  std_logic;
        S                 : out std_logic);
end entity;

architecture ARCH of MEALY_FSM_SO3 is
  type StateType is (Idle, Go1, Go2);
  signal State : StateType;
  signal cnt   : integer range 0 to 10;
begin
  process (Clk, Reset)
  begin
    if Reset = '1' then
      State <= Idle;
      S <= '0';
      cnt <= 0;
    elsif rising_edge(Clk) then
      case State is
        when Idle =>
          if Start = '1' then
            State <= Go1;
          end if;
        when Go1 =>
          cnt <= cnt + 1;                    -- signal: updated at the END
          if (cnt = 9) then                  -- so we read the OLD value
            State <= Go2;
            S <= '1';
          end if;
        when Go2 =>
          State <= Idle;
          S <= '0';
          cnt <= 0;
      end case;
    end if;
  end process;
end architecture;
