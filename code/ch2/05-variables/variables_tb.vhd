library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity variables_tb is
end entity;

architecture RTL of variables_tb is
  signal A, B, C, F : std_logic := '0';
  signal a4         : std_logic_vector(0 to 3) := "0000";
  signal s          : std_logic;
begin
  U1 : entity work.Example_Variable port map (A, B, C, F);
  U2 : entity work.parite           port map (a4, s);

  stimulus : process
    variable v    : unsigned(3 downto 0);
    variable ones : natural;
  begin
    for k in 0 to 7 loop
      v := to_unsigned(k, 4);
      A <= v(2); B <= v(1); C <= v(0);
      wait for 10 ns;
      assert F = not ((v(2) and v(1)) or v(0)) report "Example_Variable wrong" severity error;
    end loop;

    for k in 0 to 15 loop
      v := to_unsigned(k, 4);
      a4 <= std_logic_vector(v);
      wait for 10 ns;
      ones := 0;
      for i in 0 to 3 loop
        if v(i) = '1' then ones := ones + 1; end if;
      end loop;
      if ones mod 2 = 0 then
        assert s = '1' report "parity: even count -> s=1" severity error;
      else
        assert s = '0' report "parity: odd count -> s=0" severity error;
      end if;
    end loop;
    report "variables_tb finished" severity note;
    wait;
  end process;
end architecture;
