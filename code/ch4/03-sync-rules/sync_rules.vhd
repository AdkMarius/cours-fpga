-- Examples of the "rules for synchronous designs".

-------------------------------------------------------------------------------
-- Rule 1: counters WITHOUT combinational loop (the register breaks the loop)
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity COUNTER is                                   -- variable version
  port (CLOCK, RESET : in  std_logic;
        OUTPUT       : out std_logic_vector(7 downto 0));
end entity;

architecture arch of COUNTER is
begin
  process (CLOCK)
    variable COUNT : unsigned(7 downto 0) := "00000000";
  begin
    if RESET = '1' then
      COUNT := "00000000";
    elsif rising_edge(CLOCK) then
      COUNT := COUNT + 1;
    end if;
    OUTPUT <= std_logic_vector(COUNT);
  end process;
end architecture;

-------------------------------------------------------------------------------
-- Rule 3, exercise 1: how many flip-flops?  -> 1 (V is a wire, REG a register)
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity and_reg is
  port (CLOCK : in  std_logic;
        INPUT : in  std_logic_vector(7 downto 0);
        REG   : out std_logic);
end entity;

architecture arch of and_reg is
begin
  process (CLOCK)
    variable V : std_logic;
  begin
    if rising_edge(CLOCK) then
      V := '1';                      -- assigned BEFORE being read -> wire
      for I in 0 to 7 loop
        V := V and INPUT(I);
      end loop;
      REG <= V;                      -- signal in a clocked process -> register
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
-- Rule 3, exercise 2: how many flip-flops?  -> 9 (COUNT 8 + OUTPUT 1)
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity COUNTER2 is
  port (CLOCK, RESET : in  std_logic;
        OUTPUT       : out std_logic);
end entity;

architecture arch of COUNTER2 is
begin
  process (CLOCK)
    variable COUNT : unsigned(7 downto 0) := "00000000";
  begin
    if rising_edge(CLOCK) then
      if RESET = '1' then
        COUNT := "00000000";
      else
        COUNT := COUNT + 1;          -- READ before being assigned -> register
      end if;
      OUTPUT <= COUNT(7);
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
-- Rule 3, exercise 3: Q and QB with ONE flip-flop
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity bascule_D is
  port (CLOCK, Data : in  std_logic;
        Q, QB       : out std_logic);
end entity;

architecture two_ff of bascule_D is               -- original: 2 flip-flops
begin
  process (CLOCK)
  begin
    if rising_edge(CLOCK) then
      Q  <= Data;
      QB <= not Data;
    end if;
  end process;
end architecture;

architecture one_ff of bascule_D is               -- solution: 1 flip-flop
  signal Q_out : std_logic;
begin
  process (CLOCK)
  begin
    if rising_edge(CLOCK) then
      Q_out <= Data;
    end if;
  end process;
  Q  <= Q_out;
  QB <= not Q_out;                                -- cannot read Q (it's an out)
end architecture;

-------------------------------------------------------------------------------
-- Rule 5: three equivalent ways to detect the rising edge
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity edge_styles is
  port (CLK, Reset, D : in  std_logic;
        Q1, Q2, Q3    : out std_logic);
end entity;

architecture arch of edge_styles is
begin
  p1 : process (CLK)
  begin
    if rising_edge(CLK) then                      -- recommended
      Q1 <= D;
    end if;
  end process;

  p2 : process (CLK)
  begin
    if CLK'event and CLK = '1' then               -- older style
      Q2 <= D;
    end if;
  end process;

  p3 : process                                    -- empty sensitivity list
  begin
    wait until rising_edge(CLK);                  -- synthesizable "wait until"
    if Reset = '1' then                           -- (only a SYNCHRONOUS reset)
      Q3 <= '0';
    else
      Q3 <= D;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
-- Rule 6a: test the other inputs (enable) AFTER the clock edge
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity bascule_en is
  port (CLK, Reset, D, enable : in  std_logic;
        Q                     : out std_logic);
end entity;

architecture arch of bascule_en is
begin
  process (CLK, Reset)
  begin
    if (Reset = '1') then
      Q <= '0';
    elsif rising_edge(CLK) then
      if (enable = '1') then
        Q <= D;
      end if;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
-- Rule 6b: edge detector for an input that is NOT the clock
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity detect_fronts is
  port (clk, rst_n, entree : in  std_logic;
        fm, fd             : out std_logic);     -- rising / falling edge pulses
end entity;

architecture RTL of detect_fronts is
  signal Q1, Q2 : std_logic;
begin
  process (clk, rst_n)
  begin
    if rst_n = '0' then                          -- active-low reset
      Q1 <= '0'; Q2 <= '0';
    elsif rising_edge(clk) then
      Q1 <= entree;                              -- value now
      Q2 <= Q1;                                  -- value one cycle ago
    end if;
  end process;

  fm <= Q1 and (not Q2);                         -- was 0, now 1 -> rising edge
  fd <= Q2 and (not Q1);                         -- was 1, now 0 -> falling edge
end architecture;

-------------------------------------------------------------------------------
-- Rule 6b example: toggle a LED on every button press
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity bouton_led is
  port (clk, rst_n, bouton : in  std_logic;
        led                : out std_logic);
end entity;

architecture RTL of bouton_led is
  signal led_out, fm : std_logic;
begin
  detect_f : entity work.detect_fronts
    port map (clk => clk, rst_n => rst_n, fm => fm, fd => open, entree => bouton);

  process (clk, rst_n)
  begin
    if rst_n = '0' then
      led_out <= '0';
    elsif rising_edge(clk) then
      if fm = '1' then
        led_out <= not led_out;
      end if;
    end if;
  end process;

  led <= led_out;
end architecture;

-------------------------------------------------------------------------------
-- Rule 6b: debouncer for a bouncing button (button must stay stable
-- for stable_time ms before its new value is accepted)
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity debounce is
  generic (
    clk_freq    : integer := 50_000_000;  -- system clock frequency in Hz
    stable_time : integer := 10);         -- time in ms the button must stay stable
  port (
    clk     : in  std_logic;
    reset_n : in  std_logic;
    button  : in  std_logic;
    result  : out std_logic);
end debounce;

architecture logic of debounce is
  signal flipflops   : std_logic_vector(1 downto 0);
  signal counter_set : std_logic;
begin
  -- restart the counter whenever the input changes
  counter_set <= flipflops(0) xor flipflops(1);

  process (clk, reset_n)
    variable count : integer range 0 to clk_freq * stable_time / 1000;
  begin
    if (reset_n = '0') then
      flipflops(1 downto 0) <= "00";
      result <= '0';
    elsif (clk'event and clk = '1') then
      flipflops(0) <= button;
      flipflops(1) <= flipflops(0);
      if (counter_set = '1') then                       -- input changed
        count := 0;
      elsif (count < clk_freq * stable_time / 1000) then  -- not stable long enough
        count := count + 1;
      else                                              -- stable: accept it
        result <= flipflops(1);
      end if;
    end if;
  end process;
end logic;
