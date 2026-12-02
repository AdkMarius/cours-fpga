# 2.5 Processes and sequential statements

*Les processus et les instructions séquentielles*

## Why processes?

Some functions are easier to describe **step by step**: "if this, then that, otherwise…". For that, VHDL has the **process**. Inside a process, statements are read **one after the other** (sequentially).

```vhdl
[process_name :] process (sensitivity_list)
begin
   -- sequential statements
end process [process_name];
```

### The 4 rules of a process

1. The process **runs automatically every time one of the signals in its sensitivity list changes value**.
2. Its statements are executed **sequentially**, top to bottom.
3. ⚠️ **Signal assignments inside a process only take effect at the end of the process.** Until then, reading a signal gives its **old** value (see [2.6 delta delay](delta-variables.md)).
4. ⚠️ The concurrent conditional and selected assignments (`when…else`, `with…select`) are **not allowed inside a process**. Use `if` and `case` instead.

> [!NOTE]
> A process **as a whole** is itself a concurrent statement: several processes in one architecture run in parallel with each other and with the concurrent assignments.

## Two kinds of process

```mermaid
flowchart TD
    P["process"] --> C["<b>Combinational process</b><br/>sensitivity list = ALL signals it reads<br/>→ gates, muxes"]
    P --> S["<b>Sequential (synchronous) process</b><br/>sensitivity list = clock (+ async reset)<br/>→ flip-flops"]
    style C fill:#d7e8f7,color:#000,stroke:#2457a6
    style S fill:#ffe1c4,color:#000,stroke:#b35c00
```

### 1) Combinational process (*processus combinatoire*)

**Every input signal that it reads must be in its sensitivity list.**

These two descriptions are equivalent and give the same RTL (two muxes):

```vhdl
-- concurrent version                  -- process version
Y <= A when (B='0')                    process (A,B)
     else (not A) when (B='1')         begin
     else '0';                            if (B='0') then Y <= A;
                                          elsif (B='1') then Y <= not A;
                                          else Y <= '0';
                                          end if;
                                       end process;
```

> [!WARNING]
> If you forget a signal in the sensitivity list, the **simulation** won't recompute the output when that signal changes, but **synthesis** ignores the list and builds the logic anyway. Simulation and hardware then **disagree**.

### 2) Sequential process (*processus séquentiel*)

- The **clock** is in the sensitivity list.
- The process is turned into a circuit containing **flip-flops**.

**Reminder: latch vs flip-flop.** Both are 1-bit memory cells (*cellules de mémorisation*) that keep their current output. The difference is **when** they update.

| | **Latch** (*verrou*) | **Flip-flop** (*bascule*) |
|---|---|---|
| Type | **asynchronous**, sensitive to the **level** of an enable input | **synchronous**, sensitive to the **clock edge** |
| Behaviour | Transparent (Q = D) while C = 1, holds while C = 0 | Q takes D **only at the rising (↑) edge**, holds otherwise |

Latch truth table:

| C | D | $Q_{n+1}$ |
|:-:|:-:|:-:|
| 0 | X | $Q_n$ (hold) |
| 1 | 0 | 0 |
| 1 | 1 | 1 |

![Latch waveform](../assets/ch2/latch-waveform.svg)

D flip-flop truth table:

| CK | D | $Q_{n+1}$ |
|:-:|:-:|:-:|
| 0 | X | $Q_n$ |
| 1 | X | $Q_n$ |
| ↓ | X | $Q_n$ |
| ↑ | 0 | 0 |
| ↑ | 1 | 1 |

![Flip-flop waveform](../assets/ch2/ff-waveform.svg)

> [!IMPORTANT]
> Sequential processes for FPGAs are written **synchronously** (on clock edges), because the sequential logic of an FPGA is built from **flip-flops**. Latches are usually a **mistake**.

---

## The `if` statement

```vhdl
if condition then
   statements
[elsif condition then
   statements]
[else
   statements]
end if;
```

> [!WARNING]
> `if`, like every sequential statement, can **only** be used **inside a process**.

```vhdl
entity Example7 is
   port(A,B : in std_logic;
        Y   : out std_logic);
end Example7;

architecture behavioral7 of Example7 is
begin
   process (A,B)
   begin
      if (B='0') then Y <= A;
      else Y <= '0';
      end if;
   end process;
end behavioral7;
```

<details markdown>
<summary><b>Question: is this process combinational or sequential?</b></summary>

**Combinational.** There is no clock, all the inputs it reads (A, B) are in the list, and Y is assigned in every case. It is just $Y = A\cdot\overline{B}$, a single AND gate.

</details>

### ⚠️ An `if` must cover every case, or you get a latch

Specification: "Y = A when B = 0, otherwise Y = 0".

```vhdl
-- ❌ cases forgotten                    -- ✅ all cases covered
process (A,B)                            process (A,B)
begin                                    begin
   if (B='0') then Y <= A;                  if (B='0') then Y <= A;
   end if;                                  else Y <= '0';
end process;                                end if;
                                         end process;
```

When B = 1, the left version **assigns nothing**. VHDL then requires Y to **keep its old value**, which needs a memory, so the synthesizer infers a **latch**:

![Latch vs AND](../assets/ch2/example7-latch-vs-and.svg)

| | Incomplete `if` | Complete `if` |
|---|---|---|
| RTL | `LATCH` (DATAIN = A, LATCH_ENABLE = not B) | a mux (0 / A) |
| Synthesis | LUT with 3 inputs, including the **fed-back output** (a combinational loop) | **one AND gate** with 2 inputs |

> [!TIP]
> **If you handle every case in an `if`, the implementation uses fewer hardware resources** and behaves as you expect.

## The `case` statement

```vhdl
case expression is
   when choice => statements;
   [when choice => statements;]
   [when others => statements;]
end case;
```

Example: a tiny ALU.

```vhdl
process(SEL, A, B)
begin
   case SEL is
      when "00"   => F <= A and B;
      when "01"   => F <= A or B;
      when "10"   => F <= A xor B;
      when others => F <= A nor B;
   end case;
end process;
```

| SEL | F |
|:-:|:-:|
| 00 | A and B |
| 01 | A or B |
| 10 | A xor B |
| 11 (and others) | A nor B |

> [!WARNING]
> Like `if`:
> - `case` can **only** be used inside a process,
> - **every choice must be handled**: end with `when others`.

## Default assignment (*affectation par défaut*)

The easiest way to **never** get a latch is to give every output a value **at the top of the process**. The later `if`/`case` statements override it when needed:

```vhdl
process (SELA, SELB, A, B)
begin
   F <= '0';                -- default assignment
   if SELA='1' then
      F <= A;               -- replaces the default
   end if;
   if SELB ='1' then
      F <= B;               -- replaces it again
   end if;
end process;
```

This works because of rule 3: only the **last** assignment executed in the process counts.

| SELB | SELA | F |
|:-:|:-:|:-:|
| 0 | 0 | 0 |
| 0 | 1 | A |
| 1 | x | **B** (the last `if` wins) |

![Default assignment RTL](../assets/ch2/default-assign.svg)

---

## Synchronous processes (*processus synchrones*)

A synchronous process is a process **sensitive to the clock edge**.

```vhdl
entity Example8 is
   port(CLK, D : in std_logic;
        Q1,Q2  : out std_logic);
end Example8;

architecture behavioral8 of Example8 is
begin
   process(CLK)
   begin
      if RISING_EDGE(CLK) then      -- rising edge ↑
         Q1 <= D;
      end if;
   end process;

   process(CLK)
   begin
      if FALLING_EDGE(CLK) then     -- falling edge ↓
         Q2 <= D;
      end if;
   end process;
end behavioral8;
```

- Both processes **run on every change of CLK** (up and down).
- The **test on the edge type** decides whether the output is updated.
- `rising_edge()` and `falling_edge()` are defined in the package **`std_logic_1164`**.
- RTL: two D flip-flops. Q2's flip-flop has an **inverted clock** input (bubble).

### Resets

Most synchronous systems need a **reset** input to put the state and outputs into a known initial value. It can be:

| | **Asynchronous reset** | **Synchronous reset** |
|---|---|---|
| Acts | **immediately** when reset changes, without waiting for the clock | **only on a clock edge** |
| Sensitivity list | `(clk, rst)` | `(clk)` |
| Code | `if rst='1' … elsif rising_edge(clk)` | `if rising_edge(clk) then if rst='1' …` |

![Async vs sync reset](../assets/ch2/reset-wave.svg)

### 🏋️ Exercise: two D flip-flops with resets

Modify `Example8` to get two D flip-flops on the **rising** edge: Q1 with an **asynchronous** reset and Q2 with a **synchronous** reset.

<details markdown>
<summary><b>Solution</b></summary>

```vhdl
entity Example9 is
   port(CLK, Reset, D : in std_logic;
        Q1,Q2         : out std_logic);
end Example9;

architecture behavioral9 of Example9 is
begin
   process(Reset, CLK)          -- async: Reset in the list
   begin
      if (Reset='1') then
         Q1 <= '0';
      elsif RISING_EDGE(CLK) then
         Q1 <= D;
      end if;
   end process;

   process(CLK)                 -- sync: only CLK
   begin
      if RISING_EDGE(CLK) then
         if (Reset='1') then
            Q2 <= '0';
         else
            Q2 <= D;
         end if;
      end if;
   end process;
end behavioral9;
```

RTL:

- **Q1**: the reset goes directly to the flip-flop's **CLRN** pin (asynchronous clear).
- **Q2**: a **mux** in front of D chooses `'0'` when Reset = 1, then the normal D flip-flop.

> On Altera/Intel FPGAs, the **synchronous reset can use more resources** than the asynchronous one, because of that extra mux.

</details>

### The rules for a synchronous process (*les règles à suivre*)

1. The sensitivity list contains **the clock, possibly the reset, and nothing else**.
2. Signals that need a defined initial state **must be initialised by the reset**.
3. Always use this template:

```vhdl
process (clk, rst)
begin
   if rst = '1' then
      -- initialisations
   elsif rising_edge(clk) then
      -- instructions
   end if;
end process;
```

### Register transfer: each assignment = one flip-flop

In a synchronous process, **every signal assigned inside `if rising_edge(clk)` becomes a flip-flop**.

```vhdl
entity Example10 is
   port(CLK, A,B : in std_logic;
        R        : out std_logic);
end Example10;

architecture behavioral10 of Example10 is
   signal P, Q: std_logic;
begin
   process(CLK)
   begin
      if RISING_EDGE(CLK) then
         P <= A and B;
         Q <= P;
         R <= not Q;
      end if;
   end process;
end behavioral10;
```

![Example10 RTL](../assets/ch2/example10-rtl.svg)

Because of rule 3 (signals update at the end of the process), at each edge **Q receives the old value of P** and **R receives the negation of the old value of Q**:

![Example10 waveform](../assets/ch2/example10-wave.svg)

| Clock edge | A | B | P | Q | R |
|:-:|:-:|:-:|:-:|:-:|:-:|
| 1 | 0 | 1 | 0 | U | U |
| 2 | 1 | 0 | 0 | 0 | U |
| 3 | 0 | 1 | 0 | 0 | 1 |
| 4 | 0 | 0 | 0 | 0 | 1 |
| 5 | 1 | 1 | **1** | 0 | 1 |
| 6 | 0 | 0 | 0 | **1** | 1 |
| 7 | 0 | 0 | 0 | 0 | **0** |

(U = uninitialised: there is no reset in this example.) The value 1 produced at edge 5 reaches R at edge 7.

> [!IMPORTANT]
> When each statement of a clocked process depends on the result of the previous one, you get a **chain of flip-flops** and the outputs are **delayed** by one clock cycle per stage. This is called a **pipeline**.

### 🏋️ Exercise: make Q and R change as soon as P changes

<details markdown>
<summary><b>Solution</b></summary>

Move `Q` and `R` **out of the process** so they become concurrent statements (plain wires and gates):

```vhdl
architecture behavioral11 of Example11 is
   signal P, Q: std_logic;
begin
   Q <= P;
   R <= not Q;

   process(CLK)
   begin
      if RISING_EDGE(CLK) then
         P <= A and B;
      end if;
   end process;
end behavioral11;
```

![Example11 RTL](../assets/ch2/example11-rtl.svg)

There is now **one** flip-flop (P) followed by an inverter.

</details>

▶ Runnable: `code/ch2/04-processes/` checks the latch behaviour, the ALU, the default assignment, both resets, and the 3-cycle delay of `Example10` against the 1-cycle delay of `Example11`.

---

## Loops: `for` and `while`

*Les boucles for et while*

```vhdl
for PARAMETER in LOOP_RANGE loop        while CONDITION loop
   ...                                     ...
end loop;                               end loop;
```

**Example: a 4-stage shift register** (*registre à décalage*). At each clock edge, every bit moves one stage to the right.

![Shift register](../assets/ch2/shift-register.svg)

**Version 1: one line per flip-flop**

```vhdl
architecture RTL of registre_decalage is
   signal Q1,Q2,Q3 : std_logic;
begin
   process(Rst,Clk)
   begin
      if Rst = '1' then
         serial_out <= '0'; Q1<='0'; Q2<='0'; Q3<='0';
      Elsif rising_edge(clk) then
         serial_out <= Q3;
         Q3 <= Q2;
         Q2 <= Q1;
         Q1 <= serial_in;
      End if;
   End process;
End architecture;
```

**Version 2: with `for` loops**

```vhdl
architecture RTL of registre_decalage_for is
   signal Q : std_logic_vector (3 downto 1);
begin
   process(Rst,Clk)
   begin
      if Rst = '1' then
         serial_out <= '0';
         for i in 1 to 3 loop
            Q(i)<='0';
         end loop;
      Elsif rising_edge(clk) then
         serial_out <= Q(3);
         for i in 2 downto 1 loop
            Q(i+1)<=Q(i);
         end loop;
         Q(1) <= serial_in;
      End if;
   End process;
End architecture;
```

The **index of a `for` loop doesn't need to be declared**.

**Version 3: with `while` loops.** The counter must be a **variable** (see [2.6](delta-variables.md)):

```vhdl
process(Rst,Clk)
   variable i:integer;
begin
   if Rst = '1' then
      serial_out <= '0';
      i:=1;
      while i<=3 loop
         Q(i)<='0';
         i:=i+1;
      end loop;
   Elsif rising_edge(clk) then
      serial_out <= Q(3);
      i:=2;
      while i>=1 loop
         Q(i+1)<=Q(i);
         i:=i-1;
      end loop;
      Q(1) <= serial_in;
   End if;
End process;
```

> [!WARNING]
> **A loop must have a known number of iterations to be synthesizable.** The synthesizer **unrolls** the loop, copying the hardware once per iteration, so it must know how many times.
>
> - Forget `i := i-1;` → the loop never ends. Quartus: *"loop must terminate within 10,000 iterations"*.
> - Loop on a flag such as `while stop=false loop` without a proper exit → Quartus can't bound it and reports *"index value 0 is outside the range (3 downto 1) of object Q"*.

> [!TIP]
> A loop in VHDL does **not** mean "repeat over time". It means "**replicate this hardware N times**". All iterations exist in parallel in the circuit.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. When does a process run?</b></summary>

Every time a signal of its sensitivity list changes value. A process without a sensitivity list must use `wait` statements (testbenches only).

</details>

<details markdown>
<summary><b>2. Why does an incomplete <code>if</code> produce a latch?</b></summary>

In the cases where the output isn't assigned, VHDL says it **keeps its old value**. Keeping a value needs memory, and without a clock that memory is a level-sensitive **latch**.

</details>

<details markdown>
<summary><b>3. What should the sensitivity list of a synchronous process contain?</b></summary>

The clock, plus the reset if the reset is asynchronous. Nothing else.

</details>

<details markdown>
<summary><b>4. In <code>Example10</code>, how many flip-flops are there, and why?</b></summary>

Three (P, Q, R): each signal assigned under `rising_edge(CLK)` becomes a register.

</details>
