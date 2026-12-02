# 3.5 Arrays and memories

## Array types and subtypes (*types et sous-types tableau*)

You can define a subtype for a bus width that you use everywhere, and put it in a package:

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.all;

package BusType is
   subtype DataBus is STD_LOGIC_VECTOR(7 downto 0);
end package Bustype;
```

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.all;
Use WORK.BusType.all;

Entity Reg is
   port( CLK : in  std_logic;
         D   : in  DataBus;
         Q   : out DataBus);
End entity;

architecture arch of Reg is
begin
   process(clk)
   begin
      if rising_edge(clk) then
         Q<=D;
      end if;
   end process;
end architecture;
```

Change the width **once** in the package and every design that uses `DataBus` follows.

### Unconstrained vs constrained arrays

**Unconstrained array** (*tableau non contraint*): the size is chosen later, when a signal is declared. This is how `std_logic_vector` is defined:

```vhdl
type STD_LOGIC_VECTOR is array (NATURAL range <>) of STD_LOGIC;
--                              └─ index type ──┘     └ element type
```

`range <>` (the "box") means "any range of naturals". You give the actual size when you use it: `std_logic_vector(7 downto 0)`.

**Constrained array** (*tableau contraint*): the size is fixed in the type:

```vhdl
subtype Byte is STD_LOGIC_VECTOR(7 downto 0);

type RAM1Kx8 is array (0 to 1023) of Byte;   -- 1024 words of 8 bits
variable RAM: RAM1Kx8;
```

An **array of vectors** is exactly a **memory**: `RAM(5)` is word number 5 (a `Byte`), and `RAM(5)(0)` is bit 0 of that word.

```text
            bit: 7 6 5 4 3 2 1 0
RAM(0)    →     [ . . . . . . . . ]
RAM(1)    →     [ . . . . . . . . ]
   ...
RAM(1023) →     [ . . . . . . . . ]
```

---

## Using arrays to describe a memory

*Utilisation du type array pour la description d'une mémoire*

### Example 1: dual-port memory (*mémoire avec deux ports de données*)

One **write** port and one **read** port, each with its own address:

```vhdl
library ieee;
use ieee.std_logic_1164.all;
use IEEE.NUMERIC_STD.all;

entity DualPortRam is
   port ( Clock, Wr, Rd : in Std_logic;
          AddrWr, AddrRd : in Std_logic_vector(3 downto 0);
          DataWr : in Std_logic_vector(7 downto 0);
          DataRd : out Std_logic_vector(7 downto 0));
end entity;

architecture modele of DualPortRam is
   type RamType is array (0 to 15) of Std_logic_vector(7 downto 0);
   signal RAM : RamType;
begin
   process (Clock)
   begin
      if RISING_EDGE(Clock) then
         if Wr = '1' then
            Ram(To_integer(Unsigned(AddrWr))) <= DataWr;
         end if;
         if Rd = '1' then
            DataRd <= Ram(To_integer(Unsigned(AddrRd)));
         end if;
      end if;
   end process;
end architecture;
```

- 16 words × 8 bits.
- The 4-bit address is converted to an integer index with `To_integer(Unsigned(…))` (see [Exercise 4 on page 3.3](numeric-std.md)).
- **Write**: at the rising edge, if `Wr = '1'`, `DataWr` is stored at `AddrWr`.
- **Read**: at the rising edge, if `Rd = '1'`, the word at `AddrRd` goes to `DataRd`, so the read is **synchronous** (registered).

RTL result:

![Dual-port RAM](../assets/ch3/dual-port-ram.svg)

Quartus recognises the description and creates a real **`SYNC_RAM`** block (an on-chip memory), plus a register on `DataRd` enabled by `Rd`.

> [!NOTE]
> **Inferring RAM from HDL code** (*Intel Quartus Prime User Guide*):
>
> - Synthesis tools usually consider **every signal or variable with a multi-dimensional array type** as a candidate for a **RAM block**, depending on how it is assigned and read.
> - Standard tools recognise **single-port** and **simple dual-port** RAMs (one read port + one write port). Quartus also recognises **true dual-port** RAMs (two read/write ports).
> - If the tool **doesn't recognise** your RAM, it builds it out of flip-flops and logic, which can need a huge amount of resources.
>
> → **Follow the standard templates** (like the ones on this page).

### Example 2: single-port memory (*mémoire avec un seul port de données*)

Here there is **one data bus**, `Data`, used both to **write** and to **read**. It is a bidirectional port: **`inout`**.

```vhdl
library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all;

entity SinglePortRam is
   port (clk: in std_logic; Address: in Std_logic_vector(3 downto 0);
         Data: inout Std_logic_vector(7 downto 0);
         Wr, Rd: in Std_logic);
end entity;

architecture Behaviour of SinglePortRam is
   type RamType is array (0 to 15) of Std_logic_vector(7 downto 0);
   signal RAM : RamType;
   signal data_out:Std_logic_vector(7 downto 0):=(others =>'Z');
begin
   Data <=data_out when (Rd='1' and Wr='0') else (others=>'Z');

   process (clk)
   begin
      if rising_edge(clk) then
         if(Wr = '1') then
            RAM(To_integer(Unsigned(Address))) <= Data;
         elsif (Rd = '1') then
            data_out <= RAM(To_integer(Unsigned(Address)));
         end if;
      end if;
   end process;
end architecture;
```

The key line is the **tri-state buffer** on the data bus:

```vhdl
Data <= data_out when (Rd='1' and Wr='0') else (others=>'Z');
```

![inout port](../assets/ch3/inout-port.svg)

| Situation | OE of the output tri-state | `Data` port behaves as |
|---|:-:|---|
| **Read** (`Rd='1'`, `Wr='0'`) | 1, passing | **output**: the RAM drives `data_out` onto the bus |
| **Write** | 0, blocking (`'Z'`) | **input**: someone outside drives the bus, and the RAM stores it |

> [!WARNING]
> To read from the memory, the **writing tri-state** (the one outside, driving `Data` into the RAM) **must be disabled**: only **one path** may be active at a time. That tri-state is outside the memory module, so it is disabled:
>
> - either by a **module outside** the RAM,
> - or, in **simulation**, by having the testbench assign **`(others => 'Z')`** to `Data` when it's not writing.
>
> Otherwise both sides drive the bus and you get `'X'` (see the [resolution function](std-logic.md#the-resolution-function)).

From the testbench (`code/ch3/04-memory/rams_tb.vhd`):

```vhdl
-- write: the testbench drives the bus
Wr2 <= '1'; Data <= std_logic_vector(to_unsigned(k + 100, 8));
...
-- read: the testbench RELEASES the bus first
Wr2 <= '0';
Data <= (others => 'Z');
Rd2 <= '1';     -- now the RAM drives Data
```

▶ Runnable: `code/ch3/04-memory/` writes all 16 words of the dual-port RAM and reads them back, then does the same through the `inout` bus of the single-port RAM.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Declare a memory of 256 words of 16 bits.</b></summary>

```vhdl
type Mem256x16 is array (0 to 255) of std_logic_vector(15 downto 0);
signal MEM : Mem256x16;
```

</details>

<details markdown>
<summary><b>2. Why is there a <code>To_integer(Unsigned(...))</code> around the address?</b></summary>

Array indexes are **integers**, but the address port is a `std_logic_vector`. SLV → unsigned is a cast, then unsigned → integer uses `to_integer`.

</details>

<details markdown>
<summary><b>3. In the single-port RAM, what happens if the testbench keeps driving <code>Data</code> during a read?</b></summary>

Two drivers on the same bus: every bit where they disagree becomes `'X'`.

</details>
