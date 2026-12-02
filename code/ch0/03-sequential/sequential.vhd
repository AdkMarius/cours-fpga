-- Flip-flops and counters "from the inside".
-- Gate delays ("after") make the internal behaviour visible in simulation;
-- they are ignored by synthesis.

-------------------------------------------------------------------------------
-- RS latch with two NOR gates (asynchronous)
--   S=1,R=0: SET (Q=1)   S=0,R=1: RESET (Q=0)   S=R=0: MEMORY   S=R=1: "forbidden"
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity rs_nor is
  port (S, R   : in  std_logic;
        Q, Qb  : out std_logic);
end entity;

architecture gates of rs_nor is
  signal q_i  : std_logic := '0';
  signal qb_i : std_logic := '1';
begin
  q_i  <= R nor qb_i after 1 ns;     -- the two outputs are fed back: memory!
  qb_i <= S nor q_i  after 1 ns;
  Q  <= q_i;
  Qb <= qb_i;
end architecture;

-------------------------------------------------------------------------------
-- D latch (RS latch with enable + inverter): transparent while E = 1
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity d_latch is
  port (D, E : in  std_logic;
        Q    : out std_logic);
end entity;

architecture gates of d_latch is
  signal Sp, Rp, qq, qb : std_logic;
begin
  Sp <= E and D       after 1 ns;    -- S' = E.D
  Rp <= E and not D   after 1 ns;    -- R' = E.(not D)
  RS : entity work.rs_nor port map (S => Sp, R => Rp, Q => qq, Qb => qb);
  Q <= qq;
end architecture;

-------------------------------------------------------------------------------
-- Master-slave D flip-flop = two D latches with complementary enables.
-- Master open while CLK = 1, slave open while CLK = 0
-- -> Q takes D at the FALLING edge of CLK (as in the course figure).
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity dff_master_slave is
  port (D, CLK : in  std_logic;
        Q      : out std_logic);
end entity;

architecture structure of dff_master_slave is
  signal clk_n, qm : std_logic;
begin
  clk_n <= not CLK;
  master : entity work.d_latch port map (D => D,  E => CLK,   Q => qm);
  slave  : entity work.d_latch port map (D => qm, E => clk_n, Q => Q);
end architecture;

-------------------------------------------------------------------------------
-- JK flip-flop (behavioural): J=K=1 -> TOGGLE
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity jk_ff is
  port (CLK, J, K : in  std_logic;
        Q         : out std_logic);
end entity;

architecture rtl of jk_ff is
  signal q_i : std_logic := '0';
begin
  process (CLK)
  begin
    if rising_edge(CLK) then
      -- characteristic equation: Q+ = J.(not Q) + (not K).Q
      q_i <= (J and not q_i) or ((not K) and q_i);
    end if;
  end process;
  Q <= q_i;
end architecture;

-------------------------------------------------------------------------------
-- 4-bit ASYNCHRONOUS (ripple) counter: each stage is clocked by the previous Q.
-- 2 ns per stage: watch the transient states (7 -> 6 -> 4 -> 0 -> 8).
-- !! Do not design like this on an FPGA (several clock domains). Educational only.
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity ripple_counter is
  port (CLK, CLR : in  std_logic;
        Q        : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of ripple_counter is
  signal q_i : std_logic_vector(3 downto 0) := "0000";
begin
  stage0 : process (CLK, CLR)
  begin
    if CLR = '1' then
      q_i(0) <= '0';
    elsif falling_edge(CLK) then
      q_i(0) <= not q_i(0) after 2 ns;
    end if;
  end process;

  stages : for i in 1 to 3 generate
    process (q_i(i-1), CLR)
    begin
      if CLR = '1' then
        q_i(i) <= '0';
      elsif falling_edge(q_i(i-1)) then     -- clocked by the previous bit!
        q_i(i) <= not q_i(i) after 2 ns;
      end if;
    end process;
  end generate;
  Q <= q_i;
end architecture;

-------------------------------------------------------------------------------
-- SYNCHRONOUS counter modulo 10 (BCD): decode 9, synchronous clear
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter_mod10 is
  port (CLK, CLR : in  std_logic;
        Q        : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of counter_mod10 is
  signal cnt : unsigned(3 downto 0) := "0000";
begin
  process (CLK)
  begin
    if rising_edge(CLK) then
      if CLR = '1' or cnt = 9 then          -- 1001 decoded -> back to 0
        cnt <= (others => '0');
      else
        cnt <= cnt + 1;
      end if;
    end if;
  end process;
  Q <= std_logic_vector(cnt);
end architecture;
