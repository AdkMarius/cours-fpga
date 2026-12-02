-- UART transmitter: 8 data bits, no parity, 1 stop bit ("8N1"), LSB first.
-- Frame on Tx:  idle '1' | start '0' | D0 D1 ... D7 | stop '1' | idle '1'
-- One bit lasts BIT_TICKS = CLK_FREQ / BAUD clock cycles
-- (50 MHz / 115200 = 434 cycles = 8.68 us).
library ieee;
use ieee.std_logic_1164.all;

entity uart_tx is
  generic (CLK_FREQ : positive := 50_000_000;   -- Hz
           BAUD     : positive := 115_200);     -- bits per second
  port (Clk, Reset : in  std_logic;             -- Reset: active high, asynchronous
        Start      : in  std_logic;             -- '1' for one cycle: send Data
        Data       : in  std_logic_vector(7 downto 0);
        Tx         : out std_logic;             -- serial line, idle = '1'
        Busy       : out std_logic);            -- '1' while a frame is being sent
end entity;

architecture RTL of uart_tx is
  constant BIT_TICKS : positive := CLK_FREQ / BAUD;
  type StateType is (Idle, StartBit, DataBits, StopBit);
  signal State   : StateType;
  signal TickCnt : integer range 0 to BIT_TICKS - 1;   -- counts the cycles of one bit
  signal BitIdx  : integer range 0 to 7;               -- which data bit is on the line
  signal Shreg   : std_logic_vector(7 downto 0);       -- parallel -> serial shift register
begin
  process (Clk, Reset)
  begin
    if Reset = '1' then
      State   <= Idle;
      Tx      <= '1';                                  -- the line rests at '1'
      Busy    <= '0';
      TickCnt <= 0;
      BitIdx  <= 0;
      Shreg   <= (others => '0');
    elsif rising_edge(Clk) then
      case State is
        when Idle =>
          Tx   <= '1';
          Busy <= '0';
          if Start = '1' then
            Shreg   <= Data;                           -- load the byte (parallel)
            Tx      <= '0';                            -- start bit
            Busy    <= '1';
            TickCnt <= 0;
            State   <= StartBit;
          end if;

        when StartBit =>
          if TickCnt = BIT_TICKS - 1 then              -- end of the start bit
            TickCnt <= 0;
            Tx      <= Shreg(0);                       -- first data bit = LSB
            Shreg   <= '1' & Shreg(7 downto 1);        -- shift right
            BitIdx  <= 0;
            State   <= DataBits;
          else
            TickCnt <= TickCnt + 1;
          end if;

        when DataBits =>
          if TickCnt = BIT_TICKS - 1 then              -- end of data bit BitIdx
            TickCnt <= 0;
            if BitIdx = 7 then
              Tx    <= '1';                            -- stop bit
              State <= StopBit;
            else
              Tx     <= Shreg(0);                      -- next bit
              Shreg  <= '1' & Shreg(7 downto 1);
              BitIdx <= BitIdx + 1;
            end if;
          else
            TickCnt <= TickCnt + 1;
          end if;

        when StopBit =>
          if TickCnt = BIT_TICKS - 1 then              -- end of the stop bit
            TickCnt <= 0;
            Busy    <= '0';
            State   <= Idle;
          else
            TickCnt <= TickCnt + 1;
          end if;
      end case;
    end if;
  end process;
end architecture;
