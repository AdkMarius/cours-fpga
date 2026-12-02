-- Testbench for mux2: tries all 8 input combinations and checks Y.
library ieee;
use ieee.std_logic_1164.all;

entity mux2_tb is
end entity mux2_tb;

architecture RTL of mux2_tb is
  signal A, B, SEL, Y : std_logic := '0';
begin
  -- Device Under Test (DUT)
  DUT : entity work.mux2
    port map (A => A, B => B, SEL => SEL, Y => Y);

  stimulus : process
    variable v : std_logic_vector(2 downto 0);
    variable expected : std_logic;
  begin
    for i in 0 to 7 loop
      -- build the 3 inputs from the loop counter: SEL B A
      case i is
        when 0 => v := "000"; when 1 => v := "001";
        when 2 => v := "010"; when 3 => v := "011";
        when 4 => v := "100"; when 5 => v := "101";
        when 6 => v := "110"; when others => v := "111";
      end case;
      SEL <= v(2); B <= v(1); A <= v(0);
      wait for 10 ns;
      if v(2) = '0' then expected := v(0); else expected := v(1); end if;
      assert Y = expected
        report "mux2 error for SEL B A = " & std_logic'image(v(2)) &
               std_logic'image(v(1)) & std_logic'image(v(0))
        severity error;
    end loop;
    report "mux2_tb finished" severity note;
    wait;  -- stop forever, otherwise run -all never ends
  end process;
end architecture RTL;
