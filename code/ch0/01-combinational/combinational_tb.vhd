library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity combinational_tb is
end entity;

architecture sim of combinational_tb is
  signal x, y, z, F_xor, F_mux : std_logic := '0';
  signal E4                     : std_logic_vector(3 downto 0) := "0000";
  signal A2                     : std_logic_vector(1 downto 0);
  signal en                     : std_logic := '1';
  signal addr                   : std_logic_vector(2 downto 0) := "000";
  signal Y8                     : std_logic_vector(7 downto 0);
  signal B, G, B_back, G_prev   : std_logic_vector(3 downto 0) := "0000";
begin
  U1 : entity work.xor_nand         port map (x, y, F_xor);
  U2 : entity work.mux_function     port map (x, y, z, F_mux);
  U3 : entity work.priority_encoder port map (E4, A2);
  U4 : entity work.decoder3to8      port map (en, addr, Y8);
  U5 : entity work.gray_code        port map (B, G, B_back);

  process
    variable v    : unsigned(3 downto 0);
    variable exp  : std_logic;
    variable diff : natural;
  begin
    -- XOR with 4 NANDs, and the mux function generator: all 8 combinations
    for k in 0 to 7 loop
      v := to_unsigned(k, 4);
      x <= v(2); y <= v(1); z <= v(0);
      wait for 10 ns;
      assert F_xor = (v(2) xor v(1)) report "xor_nand" severity error;
      exp := (v(2) and v(1) and not v(0)) or (not v(2) and not v(1) and v(0)) or (v(1) and v(0));
      assert F_mux = exp report "mux_function" severity error;
    end loop;

    -- priority encoder: the highest active input wins
    E4 <= "0001"; wait for 10 ns; assert A2 = "00" severity error;
    E4 <= "0011"; wait for 10 ns; assert A2 = "01" severity error;
    E4 <= "0110"; wait for 10 ns; assert A2 = "10" severity error;
    E4 <= "1111"; wait for 10 ns; assert A2 = "11" severity error;

    -- decoder: exactly one output at 1, the one numbered by addr
    for k in 0 to 7 loop
      addr <= std_logic_vector(to_unsigned(k, 3));
      wait for 10 ns;
      assert unsigned(Y8) = shift_left(to_unsigned(1, 8), k) report "decoder" severity error;
    end loop;

    -- Gray: consecutive values differ by exactly one bit, and the round trip works
    for k in 0 to 15 loop
      B <= std_logic_vector(to_unsigned(k, 4));
      wait for 10 ns;
      assert B_back = B report "Gray -> binary" severity error;
      if k > 0 then
        diff := 0;
        for i in 0 to 3 loop
          if G(i) /= G_prev(i) then diff := diff + 1; end if;
        end loop;
        assert diff = 1 report "Gray: more than one bit changed" severity error;
      end if;
      G_prev <= G;
    end loop;

    report "combinational_tb finished" severity note;
    wait;
  end process;
end architecture;
