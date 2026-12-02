-- Testbench, in two parts:
--  1. loopback: uart_tx -> uart_rx, checks the bytes and the bit duration;
--  2. the testbench plays the PC: sends characters to uart_echo at the
--     real 115200 baud (8.68 us per bit, its own timing, not the FPGA clock)
--     and decodes the echo coming back.
library ieee;
use ieee.std_logic_1164.all;

entity uart_tb is
end entity;

architecture RTL of uart_tb is
  constant CLK_PERIOD : time := 20 ns;                  -- 50 MHz
  constant BIT_PC     : time := 8681 ns;                -- 1 s / 115200, as seen by the PC

  signal Clk   : std_logic := '0';
  signal Reset : std_logic := '1';
  signal Done  : boolean := false;

  -- part 1 signals
  signal Start, Line, Busy, Valid : std_logic;
  signal TxData, RxData           : std_logic_vector(7 downto 0) := (others => '0');

  -- part 2 signals
  signal KEY    : std_logic_vector(3 downto 0) := "1110";   -- KEY(0) pressed = reset
  signal PcTx   : std_logic := '1';                         -- PC -> FPGA
  signal FpgaTx : std_logic;                                -- FPGA -> PC
  signal LEDR   : std_logic_vector(9 downto 0);
  signal HEX0   : std_logic_vector(6 downto 0);
  signal HEX1   : std_logic_vector(6 downto 0);
  signal PcGot  : std_logic_vector(7 downto 0);              -- last byte the PC received
  signal PcNb   : natural := 0;                              -- how many bytes it received
begin
  Clk <= not Clk after CLK_PERIOD / 2 when not Done else '0';

  -- Part 1: loopback
  UTX : entity work.uart_tx port map (Clk, Reset, Start, TxData, Line, Busy);
  URX : entity work.uart_rx port map (Clk, Reset, Line, RxData, Valid);

  -- Part 2: echo top level
  ECHO : entity work.uart_echo
    port map (CLOCK_50 => Clk, KEY => KEY, UART_RXD => PcTx, UART_TXD => FpgaTx,
              LEDR => LEDR, HEX0 => HEX0, HEX1 => HEX1);

  stim : process
    type ByteArray is array (natural range <>) of std_logic_vector(7 downto 0);
    constant BYTES : ByteArray := (x"4B", x"00", x"FF", x"A5", x"55");
    constant CHARS : ByteArray := (x"41", x"7A");       -- 'A' and 'z' in ASCII
    variable t0    : time;

    -- the PC sends one byte: start, 8 bits LSB first, stop
    procedure pc_send (b : std_logic_vector(7 downto 0)) is
    begin
      PcTx <= '0';  wait for BIT_PC;            -- start bit
      for i in 0 to 7 loop
        PcTx <= b(i);  wait for BIT_PC;         -- LSB first
      end loop;
      PcTx <= '1';  wait for BIT_PC;            -- stop bit
    end procedure;

  begin
    Start <= '0';
    wait for 100 ns;
    Reset  <= '0';
    KEY(0) <= '1';                              -- release the echo reset
    wait until rising_edge(Clk);

    ---------------------------------------------------------------- part 1
    for k in BYTES'range loop
      TxData <= BYTES(k);
      Start  <= '1';
      wait until rising_edge(Clk);
      Start  <= '0';
      if k = 0 then
        -- 0x4B = 01001011: start bit '0', then D0 = '1' -> measure one bit time
        wait until Line = '0';
        t0 := now;
        wait until Line = '1';
        assert now - t0 = 434 * CLK_PERIOD
          report "a bit must last 434 clock cycles (8.68 us)" severity error;
        report "bit time measured = " & time'image(now - t0);
      end if;
      wait until rising_edge(Clk) and Valid = '1';
      assert RxData = BYTES(k)
        report "loopback: wrong byte received" severity error;
      wait until Busy = '0';
    end loop;
    report "part 1 (loopback) done";

    ---------------------------------------------------------------- part 2
    for k in CHARS'range loop
      pc_send(CHARS(k));
      wait until PcNb = k + 1;                  -- the echo has come back
      assert PcGot = CHARS(k) report "echo is wrong" severity error;
      assert LEDR(7 downto 0) = CHARS(k) report "LEDR must show the byte" severity error;
    end loop;
    -- last byte 'z' = 0x7A: HEX1 shows 7, HEX0 shows A
    assert HEX1 = "1111000" and HEX0 = "0001000" report "HEX must show 7A" severity error;
    report "part 2 (echo with the PC) done";

    report "uart_tb finished";
    Done <= true;
    wait;
  end process;

  -- The PC's receiver runs IN PARALLEL with its transmitter: the FPGA starts
  -- the echo in the middle of the stop bit, before the PC has finished sending.
  pc_rx : process
    variable b : std_logic_vector(7 downto 0);
  begin
    wait until FpgaTx = '0';                    -- start bit
    wait for BIT_PC / 2;                        -- middle of the start bit
    assert FpgaTx = '0' report "bad start bit" severity error;
    for i in 0 to 7 loop
      wait for BIT_PC;                          -- middle of bit i
      b(i) := FpgaTx;                           -- LSB first
    end loop;
    wait for BIT_PC;
    assert FpgaTx = '1' report "bad stop bit" severity error;
    PcGot <= b;
    PcNb  <= PcNb + 1;
  end process;
end architecture;
