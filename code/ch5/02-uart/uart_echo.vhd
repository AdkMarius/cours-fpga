-- Top level for the DE1-SoC: every byte received from the PC is
--   * sent back (echo), so you see what you type in the terminal,
--   * shown on LEDR(7 downto 0) and, in hexadecimal, on HEX1 HEX0.
-- UART_RXD / UART_TXD are assigned to two GPIO pins wired to a
-- USB-serial converter (converter TX -> UART_RXD, converter RX <- UART_TXD).
library ieee;
use ieee.std_logic_1164.all;

entity uart_echo is
  generic (CLK_FREQ : positive := 50_000_000;
           BAUD     : positive := 115_200);
  port (CLOCK_50 : in  std_logic;
        KEY      : in  std_logic_vector(3 downto 0);   -- KEY(0) = reset (active low)
        UART_RXD : in  std_logic;                      -- from the converter's TX
        UART_TXD : out std_logic;                      -- to the converter's RX
        LEDR     : out std_logic_vector(9 downto 0);
        HEX0     : out std_logic_vector(6 downto 0);
        HEX1     : out std_logic_vector(6 downto 0));
end entity;

architecture RTL of uart_echo is
  signal Reset   : std_logic;
  signal RxData  : std_logic_vector(7 downto 0);
  signal RxValid : std_logic;
  signal TxBusy  : std_logic;
  signal Shown   : std_logic_vector(7 downto 0);
begin
  Reset <= not KEY(0);

  RX : entity work.uart_rx
    generic map (CLK_FREQ => CLK_FREQ, BAUD => BAUD)
    port map (Clk => CLOCK_50, Reset => Reset, Rx => UART_RXD,
              Data => RxData, Valid => RxValid);

  -- Echo: start the transmitter with the byte just received.
  -- At the same baud rate, TX always finishes a frame before RX delivers
  -- the next byte, so no byte is lost.
  TX : entity work.uart_tx
    generic map (CLK_FREQ => CLK_FREQ, BAUD => BAUD)
    port map (Clk => CLOCK_50, Reset => Reset, Start => RxValid,
              Data => RxData, Tx => UART_TXD, Busy => TxBusy);

  -- Keep the last byte for the display
  process (CLOCK_50, Reset)
  begin
    if Reset = '1' then
      Shown <= (others => '0');
    elsif rising_edge(CLOCK_50) then
      if RxValid = '1' then
        Shown <= RxData;
      end if;
    end if;
  end process;

  LEDR <= TxBusy & '0' & Shown;            -- LEDR(9) lights while sending
  D0 : entity work.seg7 port map (Digit => Shown(3 downto 0), Seg => HEX0);
  D1 : entity work.seg7 port map (Digit => Shown(7 downto 4), Seg => HEX1);
end architecture;
