# 2.6 Delta delay and variables

## The delta delay (*le delta délai*)

> **The delta delay is the gap between the moment a signal is assigned and the moment its value is actually updated.**

It is an **infinitely small** step of simulated time: simulation time does not advance, but the simulator needs one "round" to propagate the new value.

```vhdl
process (A,B)
begin
   B <= A;
   C <= B;
end process;
```

Suppose A goes from 0 to 1 at time *t*:

![Delta delay](../assets/ch2/delta-delay.svg)

1. **t**: A changes → the process runs. `B <= A` **schedules** B = 1. `C <= B` reads the **current** B (still 0) and schedules C = 0.
2. **t + δ**: B becomes 1. B is in the sensitivity list, so the process runs again. `C <= B` now schedules C = 1.
3. **t + 2δ**: C becomes 1. Nothing else changes, so the simulator moves on to the next real time step.

In the waveform window you see A, B and C all change "at time t". With ModelSim's **Expanded Delta Time Mode** you can see the deltas separated.

> [!IMPORTANT]
> **Signals take their new value only at the end of the process (or at a `wait`).** Inside one run of a process, reading a signal always gives the value it had **when the process started**.

---

## Variables (*les variables*)

If you assign a **variable**, the value is updated **immediately, without delay**.

- Variables can **only be declared inside a process** (between `process(...)` and `begin`) and only exist there.
- The variable assignment operator is **`:=`**.
- The value assigned on one line **can be used on the next line**.

```vhdl
library ieee;
use ieee.std_logic_1164.all;

entity Example_Variable is
   port(A,B,C : in std_logic;
        F     : out std_logic);
end entity;

architecture behavioral of Example_Variable is
begin
   process (A, B, C)
      -- variable declaration zone
      variable V: STD_LOGIC;
   begin
      V := A and B;        -- V = A·B      (immediately)
      V := V or C;         -- V = A·B + C  (uses the new V)
      F <= not V;          -- F = not(A·B + C)
   end process;
end behavioral;
```

RTL: AND → OR → NOT, so $F = \overline{AB + C}$.

### 🏋️ Exercise: redraw the circuit if V is a signal

```vhdl
architecture behavioral of Example_Signal is
   signal V:std_logic;
begin
   process (A, B, C)
   begin
      V <= A and B;
      V <= V or C;
      F <= not V;
   end process;
end behavioral;
```

<details markdown>
<summary><b>Solution</b></summary>

With a signal, **only the last assignment to V in the process counts**. `V <= A and B;` is overwritten by `V <= V or C;` before V is updated, so the first line **disappears**: it has no effect at all.

What is left:

- `V <= V or C;`: V depends on **itself**, which is a **combinational loop** (feedback).
- `F <= not V;`: F = not V.
- **A and B are not used at all.**

![Variable vs signal](../assets/ch2/variable-vs-signal.svg)

A completely different circuit, and almost certainly not what you wanted.

</details>

### Signals vs variables: summary

| | **Signal** | **Variable** |
|---|---|---|
| 1. Declared | in the architecture, **outside** processes (before `begin`) | **inside** a process |
| 2. Assignment operator | `<=` | `:=` |
| 3. Update | at the **end of the process** / after a delta | **immediately** |
| Visible | everywhere in the architecture | only in its process |
| Hardware meaning | a wire, or a flip-flop if assigned in a clocked process | an intermediate result inside a computation |

### When are variables useful? (*parmi les utilisations*)

**1. Dependent assignments** (*affectations dépendantes*): each line uses the result of the previous one, as in `Example_Variable` above.

**2. Counters in a `while` loop**: the counter must be updated **inside** the loop; you can't wait for the end of the process.

```vhdl
variable i:integer;
...
i:=2;
while i>=1 loop
   Q(i+1)<=Q(i);
   i:=i-1;           -- must be immediate, otherwise the loop never ends
end loop;
```

**3. Accumulating inside a loop.** Example: odd parity (*parité impaire*).

```vhdl
library ieee;
use ieee.std_logic_1164.all;

Entity parite is
   PORT ( a : IN std_logic_vector(0 TO 3) ;
          s : OUT std_logic );
END entity;

architecture behaviour of parite is
begin
   process(a)
      variable parite : std_logic ;
   begin
      parite := '1' ;
      FOR i in 0 to 3 LOOP
         if a(i) = '1' then
            parite := not parite;   -- flips for every '1'
         end if;
      END LOOP;
      s <= parite;
   end process;
END architecture;
```

`s` = 1 when `a` contains an **even** number of 1s, so that `a` and `s` together always have an **odd** number of 1s. That's the odd-parity bit.

| a | number of 1s | s |
|:-:|:-:|:-:|
| 0000 | 0 | 1 |
| 0001 | 1 | 0 |
| 0011 | 2 | 1 |
| 0111 | 3 | 0 |
| 1111 | 4 | 1 |

Hardware: the loop unrolls into a chain of XOR gates: $s = \overline{a_0 \oplus a_1 \oplus a_2 \oplus a_3}$.

---

## 🏋️ Exercise: delta delay with signals and a variable

```vhdl
Entity testbench is
end entity;

architecture arch of testbench is
   signal A: std_logic:='0';
   signal S: std_logic:='0';
   signal T: std_logic:='0';
begin
   stimuli: process
   begin
      wait for 10 ns;
      A<='1';
      wait;
   end process;

   p1:process(A, S)
      variable V: STD_LOGIC;
   begin
      V := A;
      S <= V;
      V := S;
      T <= V;
   end process;
end architecture;
```

When A goes from 0 to 1 (at 10 ns), process p1 is triggered.

1. What is the value of S at the end of the process, before the delta delay?
2. What is the value of V at the end of the process, before the delta delay?
3. After the process and the delta delay, S and T take their new values. What are they?
4. After the first run of the process and the delta delay, what happens next?

<details markdown>
<summary><b>Solution</b></summary>

**First run** (triggered by A: 0 → 1):

| Line | Effect |
|---|---|
| `V := A;` | V = **1** (immediate) |
| `S <= V;` | S **scheduled** to 1, but S is still **0** |
| `V := S;` | reads the current S = 0, so V = **0** |
| `T <= V;` | T scheduled to **0** (and keeps this value after the delta) |

1. **S = 0** (its new value only arrives after the delta)
2. **V = 0**
3. After the delta: **S = 1, T = 0**
4. **S changed and S is in the sensitivity list**, so p1 runs **a second time**:

| Line | Effect |
|---|---|
| `V := A;` | V = 1 |
| `S <= V;` | S = 1 (no change) |
| `V := S;` | S is now 1, so V = **1** |
| `T <= V;` | T scheduled to **1** |

After this second delta: **S = 1, T = 1**. S didn't change this time, so the process isn't triggered again and the simulation is stable.

In ModelSim, use **Expanded Delta Times Mode** and **Expand Time at Active Cursor** to see S rise at 10 ns + δ and T rise at 10 ns + 2δ.

</details>

▶ Runnable: `code/ch2/05-variables/delta_tb.vhd` prints the values of A, S and V at each run of p1:

```text
** Note: p1 run: A='0' S='0' V='0'     ← initial run at time 0
** Note: p1 run: A='1' S='0' V='0'     ← run 1 (A changed)
** Note: p1 run: A='1' S='1' V='1'     ← run 2 (S changed)
```

---

## ✅ Check yourself

<details markdown>
<summary><b>1. <code>X &lt;= '1'; Y &lt;= X;</code> in the same process, X was '0'. What does Y get?</b></summary>

`'0'`: the old value of X. X only becomes '1' after the process ends.

</details>

<details markdown>
<summary><b>2. Same question with a variable: <code>X := '1'; Y &lt;= X;</code></b></summary>

`'1'`: a variable is updated immediately.

</details>
