-- UART receiver: 8 data bits, no parity, 1 stop bit ("8N1"), LSB first.
--  1. wait for the line to go to '0' (start bit),
--  2. wait HALF a bit time: we are now in the middle of the start bit,
--  3. then sample once every bit time: always in the middle of each bit.
library ieee;
use ieee.std_logic_1164.all;

entity uart_rx is
  generic (CLK_FREQ : positive := 50_000_000;
           BAUD     : positive := 115_200);
  port (Clk, Reset : in  std_logic;
        Rx         : in  std_logic;                     -- serial line (asynchronous!)
        Data       : out std_logic_vector(7 downto 0);  -- last byte received
        Valid      : out std_logic);                    -- '1' for one cycle when Data is new
end entity;

architecture RTL of uart_rx is
  constant BIT_TICKS  : positive := CLK_FREQ / BAUD;     -- 434
  constant HALF_TICKS : positive := BIT_TICKS / 2;       -- 217
  type StateType is (Idle, StartBit, DataBits, StopBit);
  signal State            : StateType;
  signal Rx_meta, Rx_sync : std_logic;                   -- 2-flip-flop synchronizer
  signal TickCnt          : integer range 0 to BIT_TICKS - 1;
  signal BitIdx           : integer range 0 to 7;
  signal Shreg            : std_logic_vector(7 downto 0); -- serial -> parallel
begin
  process (Clk, Reset)
  begin
    if Reset = '1' then
      Rx_meta <= '1';
      Rx_sync <= '1';
      State   <= Idle;
      TickCnt <= 0;
      BitIdx  <= 0;
      Shreg   <= (others => '0');
      Data    <= (others => '0');
      Valid   <= '0';
    elsif rising_edge(Clk) then
      Rx_meta <= Rx;                 -- Rx comes from another clock domain (the PC):
      Rx_sync <= Rx_meta;            -- never use it before these 2 flip-flops
      Valid   <= '0';                -- default: a pulse lasts one cycle only

      case State is
        when Idle =>
          if Rx_sync = '0' then                        -- falling edge: start bit begins
            TickCnt <= 0;
            State   <= StartBit;
          end if;

        when StartBit =>
          if TickCnt = HALF_TICKS - 1 then             -- middle of the start bit
            TickCnt <= 0;
            if Rx_sync = '0' then                      -- still '0': real start bit
              BitIdx <= 0;
              State  <= DataBits;
            else                                       -- it was a glitch
              State  <= Idle;
            end if;
          else
            TickCnt <= TickCnt + 1;
          end if;

        when DataBits =>
          if TickCnt = BIT_TICKS - 1 then              -- middle of data bit BitIdx
            TickCnt <= 0;
            Shreg   <= Rx_sync & Shreg(7 downto 1);    -- LSB first: shift in from the left
            if BitIdx = 7 then
              State <= StopBit;
            else
              BitIdx <= BitIdx + 1;
            end if;
          else
            TickCnt <= TickCnt + 1;
          end if;

        when StopBit =>
          if TickCnt = BIT_TICKS - 1 then              -- middle of the stop bit
            TickCnt <= 0;
            if Rx_sync = '1' then                      -- valid stop bit
              Data  <= Shreg;
              Valid <= '1';
            end if;                                    -- else: framing error, byte dropped
            State <= Idle;
          else
            TickCnt <= TickCnt + 1;
          end if;
      end case;
    end if;
  end process;
end architecture;
