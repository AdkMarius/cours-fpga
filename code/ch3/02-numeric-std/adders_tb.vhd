library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adders_tb is
end entity;

architecture RTL of adders_tb is
  signal A1, B1                 : std_logic_vector(7 downto 0) := (others => '0');
  signal S_u, S_s               : std_logic_vector(7 downto 0);
  signal IA, IB                 : integer := 0;
  signal S2a, S2b               : std_logic_vector(7 downto 0);
  signal A3                     : std_logic_vector(7 downto 0) := (others => '0');
  signal B3                     : integer := 0;
  signal C3                     : signed(7 downto 0) := (others => '0');
  signal S3a, S3b, S3c          : std_logic_vector(7 downto 0);
  signal Addr                   : std_logic_vector(2 downto 0) := "000";
  signal IP                     : std_logic_vector(7 downto 0) := (others => '0');
  signal OP                     : std_logic;
begin
  U1 : entity work.ADDER(A1)        port map (A1, B1, S_u);
  U2 : entity work.ADDER(A1_signed) port map (A1, B1, S_s);
  U3 : entity work.ADDER2(A2)       port map (IA, IB, S2a);
  U4 : entity work.ADDER2(A2_bis)   port map (IA, IB, S2b);
  U5 : entity work.ADDER3(BEHAVIOUR)       port map (A3, B3, C3, S3a);
  U6 : entity work.ADDER3(BEHAVIOUR_int)   port map (A3, B3, C3, S3b);
  U7 : entity work.ADDER3(BEHAVIOUR_mixed) port map (A3, B3, C3, S3c);
  U8 : entity work.Mux8to1 port map (Addr, IP, OP);

  stimulus : process
  begin
    -- Ex.1: 100 + 27 = 127. Same bits in unsigned and signed.
    A1 <= std_logic_vector(to_unsigned(100, 8));
    B1 <= std_logic_vector(to_unsigned(27, 8));
    wait for 10 ns;
    assert unsigned(S_u) = 127 report "ADDER unsigned" severity error;
    assert S_u = S_s report "unsigned and signed sums must have the same bits" severity error;

    -- Ex.1 overflow: 200 + 100 = 300 -> 300 mod 256 = 44 (8 bits only!)
    A1 <= std_logic_vector(to_unsigned(200, 8));
    B1 <= std_logic_vector(to_unsigned(100, 8));
    wait for 10 ns;
    assert unsigned(S_u) = 44 report "ADDER wrap-around" severity error;

    -- Ex.2: 12 + 30 = 42 with both architectures
    IA <= 12; IB <= 30;
    wait for 10 ns;
    assert unsigned(S2a) = 42 and S2a = S2b report "ADDER2" severity error;

    -- Ex.3: (-5) + 20 + (-3) = 12, three architectures agree
    A3 <= std_logic_vector(to_signed(-5, 8));
    B3 <= 20;
    C3 <= to_signed(-3, 8);
    wait for 10 ns;
    assert signed(S3a) = 12 report "ADDER3 signed" severity error;
    assert S3a = S3b and S3a = S3c report "ADDER3 versions disagree" severity error;

    -- Ex.4: every address selects the right bit
    IP <= "10110010";
    for k in 0 to 7 loop
      Addr <= std_logic_vector(to_unsigned(k, 3));
      wait for 10 ns;
      assert OP = IP(k) report "Mux8to1 address " & integer'image(k) severity error;
    end loop;

    report "adders_tb finished" severity note;
    wait;
  end process;
end architecture;
