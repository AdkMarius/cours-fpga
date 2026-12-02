-- Exercise: stopwatch controller (synchronised outputs).
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity WatchController is
  port (Clk               : in  STD_LOGIC;
        Rst               : in  STD_LOGIC;
        Start_Stop, Clear : in  STD_LOGIC;
        Cnt_en, Cnt_clr   : out STD_LOGIC);
end entity;

architecture RTL of WatchController is
  type StateType is (Stopped, Start, Running, Stop, Cleared);
  signal State : StateType;
begin
  process (Clk, Rst)
  begin
    if Rst = '1' then
      State   <= Stopped;
      Cnt_en  <= '0';
      Cnt_clr <= '0';
    elsif rising_edge(Clk) then
      case State is
        when Stopped =>
          if Clear = '1' then
            State   <= Cleared;
            Cnt_clr <= '1';
          elsif Start_Stop = '1' then
            State  <= Start;
            Cnt_en <= '1';
          end if;
        when Start =>                          -- wait for the button release
          if Start_Stop = '0' then
            State <= Running;
          end if;
        when Running =>
          if Start_Stop = '1' then
            State  <= Stop;
            Cnt_en <= '0';
          end if;
        when Stop =>                           -- wait for the button release
          if Start_Stop = '0' then
            State <= Stopped;
          end if;
        when Cleared =>
          if Clear = '0' then
            State   <= Stopped;
            Cnt_clr <= '0';
          end if;
      end case;
    end if;
  end process;
end architecture;
