# VHDL cheat sheet

*Aide-mémoire*

Everything on one page. Each section links to the page that explains it.

## File skeleton ([2.1](02-vhdl-basics/structure.md))

```vhdl
library ieee;
use ieee.std_logic_1164.all;     -- std_logic, std_logic_vector
use ieee.numeric_std.all;        -- unsigned, signed, arithmetic

entity name is
   generic (N : integer := 8);                       -- optional
   port (clk, rst : in  std_logic;
         a        : in  std_logic_vector(N-1 downto 0);
         y        : out std_logic_vector(N-1 downto 0));
end entity;

architecture RTL of name is
   -- declarations: signals, constants, types, components
   signal s : std_logic_vector(N-1 downto 0);
   constant MAX : integer := 9;
begin
   -- concurrent statements, processes, instances
end architecture;
```

Port modes: `in`, `out` (can't be read inside in VHDL-93), `inout` (tri-state). Comments: `--` (and `/* */` in VHDL-2008). VHDL is **not case sensitive**.

## Types ([3.1](03-types/standard-types.md) – [3.5](03-types/arrays-memory.md))

| Type | Values / example |
|---|---|
| `std_logic` | `'0' '1' 'Z' '-'` (synthesis), `'U' 'X' 'W' 'L' 'H'` (simulation) |
| `std_logic_vector(7 downto 0)` | `"10100101"`, `x"A5"` |
| `unsigned(7 downto 0)`, `signed(7 downto 0)` | vectors with arithmetic (numeric_std) |
| `integer range 0 to 255` | always give a range: it sets the number of bits |
| `boolean` | `true`, `false` |
| enumerated | `type StateType is (Idle, Run, Stop);` |
| subtype | `subtype byte is std_logic_vector(7 downto 0);` |
| array | `type Mem is array (0 to 255) of std_logic_vector(7 downto 0);` |

## Conversions ([3.3](03-types/numeric-std.md))

```text
                 to_integer(u)                 unsigned(v)
     integer  <───────────────── unsigned  <───────────────── std_logic_vector
              ─────────────────>           ─────────────────>
              to_unsigned(i, N)            std_logic_vector(u)
```

Same with `signed` / `to_signed(i, N)`. Resize: `resize(u, 16)`. Never use `std_logic_arith` / `std_logic_unsigned` together with `numeric_std`.

## Operators ([2.2](02-vhdl-basics/signals-operators.md))

| Kind | Operators |
|---|---|
| logic | `and or nand nor xor xnor not` (no priority between them: use parentheses) |
| relational | `= /= < <= > >=` |
| arithmetic | `+ - *` (`/ mod rem` only by powers of 2 for synthesis) |
| concatenation | `&`: `"00" & a`, `a(6 downto 0) & '0'` (shift left) |
| assignment | signal `<=`, variable `:=` |

Aggregates: `(others => '0')`, `(0 => '1', others => '0')`. Attributes: `s'length`, `s'range`, `s'high`, `s'left`, `T'image(x)`.

## Concurrent statements ([2.3](02-vhdl-basics/concurrent.md))

```vhdl
y <= a and b;                                   -- simple
y <= a when sel = "00" else                     -- conditional (priority)
     b when sel = "01" else
     c;
with sel select                                 -- selected (one mux)
   y <= a when "00",
        b when "01",
        c when others;
```

## Processes ([2.5](02-vhdl-basics/processes.md))

```vhdl
-- Combinational: ALL inputs in the list, default values first (no latch)
process (a, b, sel)
begin
   y <= '0';
   if sel = '1' then
      y <= a and b;
   end if;
end process;

-- Synchronous with asynchronous reset
process (clk, rst)
begin
   if rst = '1' then
      q <= (others => '0');
   elsif rising_edge(clk) then
      if en = '1' then
         q <= d;
      end if;
   end if;
end process;
```

```vhdl
case sel is
   when "00"         => y <= a;
   when "01" | "10"  => y <= b;
   when others       => y <= c;
end case;

for i in 0 to 7 loop           -- unrolled into hardware
   y(i) <= a(7 - i);
end loop;
```

Signals are updated **at the end of the process** (delta delay); variables (`:=`) immediately ([2.6](02-vhdl-basics/delta-variables.md)).

## Components and generics ([2.4](02-vhdl-basics/components.md), [4.1](04-advanced/generics-generate.md))

```vhdl
-- direct instantiation (no component declaration needed)
U1 : entity work.counter
   generic map (N => 4)
   port map (clk => clk, rst => rst, q => count);

-- replication
gen : for i in 0 to N-1 generate
   FF : entity work.dff port map (clk => clk, d => d(i), q => q(i));
end generate;
```

## FSM with registered outputs ([4.2](04-advanced/fsm.md))

```vhdl
type StateType is (S0, S1, S2);
signal State : StateType;
...
process (clk, rst)
begin
   if rst = '1' then
      State <= S0;  Out1 <= '0';
   elsif rising_edge(clk) then
      case State is
         when S0 => if Go = '1' then State <= S1; Out1 <= '1'; end if;
         when S1 => State <= S2;  Out1 <= '0';
         when S2 => State <= S0;
      end case;
   end if;
end process;
```

## Synchronous design rules ([4.3](04-advanced/sync-design-rules.md))

1. No combinational loops. 2. Cover every case (else, others, default values): no latches. 3. Know how many flip-flops you create. 4. Prefer asynchronous reset. 5. `rising_edge` **only on the clock**. 6. Edges of other inputs with an edge detector, debounce mechanical inputs, **synchronize asynchronous inputs with 2 flip-flops** ([5.3](05-de1soc/uart-vhdl.md#why-two-flip-flops-on-rx-metastability)). 7. Short combinational paths: positive slack.

## Testbench ([2.7](02-vhdl-basics/simulation.md))

```vhdl
entity design_tb is
end entity;

architecture RTL of design_tb is
   signal clk  : std_logic := '0';
   signal rst  : std_logic := '1';
   signal done : boolean := false;
   ...
begin
   clk <= not clk after 10 ns when not done else '0';   -- 50 MHz, stops at the end
   DUT : entity work.design port map (clk => clk, rst => rst, ...);

   stim : process
   begin
      wait for 25 ns;  rst <= '0';
      a <= x"12";  wait until rising_edge(clk);
      assert y = x"24" report "wrong y" severity error;
      report "test finished";
      done <= true;
      wait;                                   -- end: run -all returns
   end process;
end architecture;
```

## DE1-SoC ([5.1](05-de1soc/board.md))

`CLOCK_50` (AF14) · `KEY` active low · `SW` not debounced · `LEDR` active high · `HEX0..5` active low `"gfedcba"` · GPIO 3.3 V · UART 115200 8N1 = 434 cycles/bit, LSB first.

## Tools ([ModelSim](tools/modelsim.md), [Quartus](tools/quartus.md))

```tcl
# ModelSim (simu.do)
vlib work
vcom -93 design.vhd            ;# lowest level first, -2008 for VHDL-2008
vcom -93 design_tb.vhd
vsim design_tb(RTL)
add wave *
run -all
```

```text
vsim -c -do "do simu.do; quit -f"                 # ModelSim without GUI
quartus_sh -t create_project.tcl prj top f1.vhd   # Quartus project
quartus_sh --flow compile prj                     # full compilation
```

Quartus checklist: top-level entity set · pins assigned · `.sdc` with 20 ns clock · recompile · Slow 1100mV 85C setup **and** hold slack > 0 · program the `.sof` on device 5CSEMA5.
