-- Rule 1 counter-example: a COMBINATIONAL LOOP that oscillates.
-- V <= (not V) and A : when A = '1', V flips forever in zero time.
-- Run "do loop.do": ModelSim stops with an "Iteration limit reached" error.
library ieee;
use ieee.std_logic_1164.all;

entity Example_rebouclage4 is
  port (A : in  std_logic;
        F : out std_logic);
end entity;

architecture behavioral of Example_rebouclage4 is
  signal V : std_logic := '0';
begin
  V <= (not V) and A;
  F <= not V;
end behavioral;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity rebouclage_tb is
end entity;

architecture arch of rebouclage_tb is
  signal A, F : std_logic;
begin
  r : entity work.Example_rebouclage4 port map (A => A, F => F);

  stimuli : process
  begin
    A <= '0';
    wait for 10 ns;
    A <= '1';            -- here the loop starts oscillating
    wait for 10 ns;
    A <= '0';
    wait for 10 ns;
    wait;
  end process;
end architecture;
