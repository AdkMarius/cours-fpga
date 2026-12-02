# 4.3 Rules for synchronous designs

*Règles à suivre lors de l'écriture des designs synchrones*

Seven rules turn "it simulates" into "it works reliably on the board".

| # | Rule |
|:-:|---|
| 1 | Don't create **combinational loops** |
| 2 | **Cover every input case** in conditional assignments (no latches) |
| 3 | **Optimise the number of flip-flops** |
| 4 | Prefer **asynchronous resets** |
| 5 | Detect the **clock edge** correctly |
| 6 | Test **other inputs after** the clock edge, and **never use `rising_edge` on a non-clock signal** |
| 7 | **Keep combinational paths short** to maximise the clock frequency |

---

## Rule 1: no combinational loops

*Ne pas générer de rebouclage combinatoire*

Don't write code that **feeds a combinational output back into its own input** (in concurrent statements or combinational processes). It is a **source of instability**.

A loop is only allowed if it goes **through a flip-flop** (a register), which "cuts" it into clock cycles:

![Combinational loop vs register](../assets/ch4/comb-loop.svg)

**❌ Not OK**: both descriptions below give a combinational loop (V depends on V):

```vhdl
-- in a combinational process                  -- as a concurrent statement
process (A, B, C)                              V <= V or (A and B and C);
begin                                          F <= not V;
   V <= V or (A and B and C);
   F <= not V;
end process;
```

**✅ OK**: a counter. `COUNT` depends on itself, but **through a register**, because the assignment is inside `rising_edge`:

```vhdl
-- variable version                            -- signal version
process (CLOCK)                                signal COUNT : UNSIGNED(7 downto 0):="00000000";
   variable COUNT : UNSIGNED(7 downto 0)       ...
            :="00000000";                      process (CLOCK)
begin                                          begin
   if RESET = '1' then                            if RESET = '1' then
      COUNT := "00000000";                           COUNT <= "00000000";
   elsif RISING_EDGE(CLOCK) then                  elsif RISING_EDGE(CLOCK) then
      COUNT := COUNT + 1;                            COUNT <= COUNT + 1;
   end if;                                        end if;
   OUTPUT <= std_logic_vector(COUNT);          end process;
end process;                                   OUTPUT <= std_logic_vector(COUNT);
```

RTL for both: adder `+1` → register `COUNT[7..0]` → back into the adder.

### An unstable circuit

```vhdl
architecture behavioral of Example_rebouclage4 is
   signal V:std_logic:='0';
begin
   V <= (not V) and A;
   F <= not V;
end behavioral;
```

When A = '1', the equation becomes V = not V. V switches 0 → 1 → 0 → 1… **with no time passing**. ModelSim **stops the simulation** as soon as A becomes `'1'`, because V and F oscillate.

▶ Runnable: `code/ch4/03-sync-rules/loop.do` reproduces it. The simulation stops at 10 ns with:

```text
** Error (suppressible): (vsim-3601) Iteration limit 5000 reached at time 10 ns.
```

---

## Rule 2: cover every input case

*Couvrir toutes les possibilités d'entrées dans les affectations avec conditions*

Write your conditions so that **no latch is generated**. Latches use **resources for nothing** and **add propagation delays**.

```vhdl
-- Example 1: incomplete if → LATCH
process (A,B)
begin
   if(B='0') then Y<=A;
   end if;               -- what if B = '1' ? → Y must remember → latch
end process;

-- Example 2: conditional assignment without a final else → LATCH
Y <= I(0) when (SEL="00")
     else I(1) when (SEL="01")
     else I(2) when (SEL="10")
     else I(3) when (SEL="11");     -- SEL = "UU", "XX"… not covered
```

Fixes (see [2.5](../02-vhdl-basics/processes.md)):

- end with a plain `else` / `when others`,
- or use a **default assignment** at the top of the process.

---

## Rule 3: optimise the use of flip-flops

*Optimiser l'utilisation des bascules flip-flop*

- Write VHDL that **limits the number of flip-flops** to what the architecture really needs.
- The synthesis tool **removes unused or redundant registers**…
- …but it **cannot change the functional architecture you described** to reduce the number of flip-flops arbitrarily.

### How does the tool infer registers?

| Element | Becomes a register when… |
|---|---|
| — | Registers are **only inferred in synchronous processes** |
| **Signal** | **always**, if it is assigned in a synchronous process |
| **Variable** assigned **before** being read | **a wire** (*assigné avant d'être lu → fil*) |
| **Variable read before** being assigned | **a register**: it must keep its value until the next run of the process (*lu avant d'être assigné → registre*) |

### 🏋️ Exercise 1: how many flip-flops?

```vhdl
entity and_reg is
   port(CLOCK: in std_logic;INPUT : in std_logic_vector(7 downto 0);
        REG : out std_logic);
end entity;

architecture arch of and_reg is
begin
   process (CLOCK)
      variable V : STD_LOGIC;
   begin
      if RISING_EDGE(CLOCK) then
         V:='1';
         for I in 0 to 7 loop
            V := V and INPUT(I);
         end loop;
         REG <= V;
      end if;
   end process;
end architecture;
```

<details markdown>
<summary><b>Solution: 1</b></summary>

- `V` is **assigned (`V := '1'`) before being read**, so it is a **wire**. The loop unrolls into an **8-input AND gate**.
- `REG` is a **signal** assigned in a synchronous process, so it is **1 register**.

RTL: `INPUT[7..0]` → 8-input AND → `REG~reg0` → REG.

</details>

### 🏋️ Exercise 2: how many flip-flops?

```vhdl
entity COUNTER2 is
   port(CLOCK, RESET: in std_logic;
        OUTPUT : out std_logic);
end entity;

architecture arch of COUNTER2 is
begin
   process (CLOCK)
      variable COUNT : UNSIGNED(7 downto 0):="00000000";
   begin
      if RISING_EDGE(CLOCK) then
         if RESET = '1' then
            COUNT := "00000000";
         else
            COUNT := COUNT + 1;
         end if;
         OUTPUT <= COUNT(7);
      end if;
   end process;
end architecture;
```

<details markdown>
<summary><b>Solution: 9</b></summary>

- In `COUNT := COUNT + 1`, `COUNT` is **read before being assigned**: it needs its value from the previous clock cycle, so it is **8 registers** (`COUNT[7..0]`).
- `OUTPUT` is a signal in a synchronous process, so it is **1 register** (`OUTPUT~reg0`).
- Total: **8 + 1 = 9**.

</details>

### 🏋️ Exercise 3: only one D flip-flop

This code generates **two** flip-flops (`Q~reg0` and `QB~reg0`). How do you rewrite it so there is **only one**?

```vhdl
entity bascule_D is
   port(CLOCK,Data: in std_logic;
        Q,QB : out std_logic);
end entity;

architecture arch of bascule_D is
begin
   process (CLOCK)
   begin
      if RISING_EDGE(CLOCK) then
         Q <= Data;
         QB <= not Data;
      end if;
   end process;
end architecture;
```

<details markdown>
<summary><b>Solution</b></summary>

Register `Data` **once**, and compute `QB` **outside** the process with an inverter:

```vhdl
architecture arch of bascule_D is
   signal Q_out:std_logic;
begin
   process (CLOCK)
   begin
      if RISING_EDGE(CLOCK) then
         Q_out <= Data;
      end if;
   end process;
   Q<=Q_out;
   QB <= not Q_out;
end architecture;
```

RTL: one flip-flop `Q_out` → Q, and an inverter → QB.

> [!WARNING]
> You can't write `QB <= not Q;`, because **Q is an output and can't be read**. Go through an **internal signal**.

</details>

---

## Rule 4: prefer asynchronous resets

*Privilégier les resets asynchrones*

Prefer **asynchronous** resets to synchronous ones, so you use **fewer resources**, on FPGAs whose flip-flops have a **dedicated asynchronous clear input** (**this is the case for the Cyclone V**).

With `Example9` from [2.5](../02-vhdl-basics/processes.md#resets) (Q1 asynchronous reset, Q2 synchronous reset), the synthesis result shows:

- **Q1**: Reset goes **directly** to the flip-flop's **CLRN** pin, so it needs no logic.
- **Q2**: Reset goes through a **LUT** (`LOGIC_CELL_COMB`, inputs D and Reset) in front of the flip-flop, which costs **one more logic cell**.

---

## Rule 5: clock events

*Les évènements du signal d'horloge*

Two ways to detect a rising edge of `clk`:

```vhdl
if rising_edge(clk) then ...            -- 1) recommended
if clk'event and clk='1' then ...       -- 2) older style, equivalent
```

`clk'event` is true **only if clk has just changed value**. The test `clk='1'` then checks that it was a **rising** edge, not a falling one.

### Other legal styles: `wait until`

```vhdl
process                               process                              process
begin                                 begin                                begin
   wait until CLK = '1';                 wait until Clk'EVENT and Clk = '1';  wait until rising_edge(CLK);
   if Reset = '1' then                   if Reset = '1' then                  if Reset = '1' then
      Q <= '0';                             Q <= '0';                            Q <= '0';
   else                                  else                                 else
      Q <= D;                               Q <= D;                              Q <= D;
   end if;                               end if;                              end if;
end process;                          end process;                         end process;
```

- Unlike the non-synthesizable `wait` processes of testbenches, **these styles are synthesizable**.
- The process must have an **empty sensitivity list**.
- ❌ Drawback: **an asynchronous reset is impossible** (the process only wakes up on the clock). For an asynchronous reset, use a process with a sensitivity list containing the **clock and the reset**.

---

## Rule 6: testing the other inputs

*Le test des entrées (autres que le clock et le reset)*

### a) Test them after the clock edge

```vhdl
-- ✅ the convention                        -- ❌ to avoid, by convention
process (CLK, Reset)                        process (CLK, Reset)
begin                                       begin
   if (Reset='1') then                         if (Reset='1') then
      Q<='0';                                     Q<='0';
   elsif rising_edge(CLK) then                 elsif enable='1' and rising_edge(CLK) then
      if(enable='1') then                         Q <= D;
         Q <= D;                               end if;
      end if;                               end process;
   end if;
end process;
```

The enable goes to the flip-flop's **ENA** pin. Keep `rising_edge(clk)` **alone** in its condition.

### b) Detecting an edge on an input that is not the clock

> [!CAUTION]
> **Never use `rising_edge()`, `falling_edge()` or `'event` on a signal other than the clock.** The synthesis tool would treat that signal as a **clock**.

**Solution**: add a module that **generates a pulse lasting one clock cycle** each time the input changes:

```vhdl
library ieee;
use ieee.std_logic_1164.all;

Entity detect_fronts is
   port(clk, rst_n, entree : in std_logic;
        fm, fd: out std_logic);
end entity;

architecture RTL of detect_fronts is
   Signal Q1,Q2 : std_logic;
begin
   PROCESS ( clk , rst_n)
   BEGIN
      if rst_n ='0' then
         Q1 <= '0'; Q2 <= '0';
      elsif rising_edge (clk) then
         Q1 <= entree;
         Q2 <= Q1;
      end if;
   end process;

   Fm <= Q1 and (not Q2);
   Fd <= Q2 and (not Q1);
end architecture;
```

![Edge detector](../assets/ch4/edge-detector.svg)

- `Q1` = the input **now** (sampled), `Q2` = the input **one cycle ago**.
- **fm** (*front montant*, rising edge) = "now 1, before 0" = `Q1 and not Q2`.
- **fd** (*front descendant*, falling edge) = "now 0, before 1" = `Q2 and not Q1`.

| Q1 (now) | Q2 (before) | fm | fd | Meaning |
|:-:|:-:|:-:|:-:|---|
| 0 | 0 | 0 | 0 | stable low |
| 1 | 0 | **1** | 0 | **rising edge** |
| 1 | 1 | 0 | 0 | stable high |
| 0 | 1 | 0 | **1** | **falling edge** |

![Edge detector waveform](../assets/ch4/edge-detector-wave.svg)

`rst_n` is an **active-low** reset (the `_n` suffix is the convention): it resets when it is `'0'`.

**Example: toggle a LED on every button press** (rising edge):

```vhdl
Entity bouton_led is
   port(clk, rst_n, bouton : in std_logic;
        led: out std_logic);
end entity;

architecture RTL of bouton_led is
   Signal led_out, fm : std_logic;
begin
   detect_f: entity work.detect_fronts
             port map (clk=>clk, rst_n=>rst_n,
                       fm=>fm, entree=>bouton);

   PROCESS ( clk , rst_n)
   BEGIN
      if rst_n ='0' then
         led_out<='0';
      elsif rising_edge (clk) then
         if fm='1' then
            led_out<= not led_out;
         end if;
      end if;
   end process;

   led<=led_out;
end architecture;
```

RTL: the `detect_fronts` block drives the **ENA** of the `led_out` flip-flop, whose D input is its own inverted output. Without the detector, the LED would toggle on **every clock cycle** while the button is held, which is millions of times per second.

### c) Bouncing inputs: the debouncer

The edge detector works well with **clean inputs**, such as the push-buttons of our board, which have no bounces. What about **external buttons** or the board's **switches**?

A mechanical contact **bounces** (*rebonds*): when pressed or released, it opens and closes several times for a few milliseconds.

![Bouncing button](../assets/ch4/bounce-wave.svg)

**Idea**: if the signal **hasn't changed for 10 ms** after a bounce, we've passed the bouncing zone and can **accept its value**. So we implement a **counter that restarts whenever the signal changes**. If it reaches 10 ms, it stops and the new value is used.

![Debouncer](../assets/ch4/debounce.svg)

```vhdl
LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY debounce IS
   GENERIC(
      --la fréquence du système en Hz
      clk_freq    : INTEGER := 50_000_000;
      --durée minimale pour laquelle le bouton doit rester stable
      stable_time : INTEGER := 10);
   PORT(
      clk     : IN  STD_LOGIC;
      reset_n : IN  STD_LOGIC;
      button  : IN  STD_LOGIC;
      result  : OUT STD_LOGIC);
END debounce;

ARCHITECTURE logic OF debounce IS
   SIGNAL flipflops   : STD_LOGIC_VECTOR(1 DOWNTO 0);
   SIGNAL counter_set : STD_LOGIC;
BEGIN

   --déterminer quand redémarrer le compteur
   counter_set <= flipflops(0) xor flipflops(1);

   PROCESS(clk, reset_n)
      --compteur pour la durée de stabilité
      VARIABLE count : INTEGER RANGE 0 TO clk_freq*stable_time/1000;
   BEGIN
      IF(reset_n = '0') THEN
         flipflops(1 DOWNTO 0) <= "00";
         result <= '0';
      ELSIF(clk'EVENT and clk = '1') THEN
         flipflops(0) <= button;
         flipflops(1) <= flipflops(0);
         --si l'entrée a changé de valeur
         IF(counter_set = '1') THEN
            count := 0;
         --si on n'a pas encore atteint la durée minimale de stabilité
         ELSIF(count < clk_freq*stable_time/1000) THEN
            count := count + 1;
         ELSE
            --si on a atteint la durée minimale de stabilité
            --délivrer le signal sans rebonds
            result <= flipflops(1);
         END IF;
      END IF;
   END PROCESS;
END logic;
```

| Part | Role |
|---|---|
| `flipflops(0)`, `flipflops(1)` (FF1, FF2) | sample the button on the clock, with the previous value one cycle behind |
| `counter_set` = FF1 xor FF2 | **1 when the input just changed**, which restarts the counter (SCLR) |
| `count` up to `clk_freq*stable_time/1000` | 50 000 000 × 10 / 1000 = **500 000 cycles = 10 ms** at 50 MHz |
| `result` (FF3, with enable) | updated **only when the counter has reached the stable time** |

> [!TIP]
> **Debounce + edge detection.** To get a clean **one-cycle pulse** from a bouncing button, plug the debouncer's `result` into `detect_fronts`. A merged version (`debounce_edge_detecter`) can also deliver `fm`/`fd` pulses directly. It uses a variable `edge` so that the pulse is sent **only once** after each stable change.

▶ Runnable: `code/ch4/03-sync-rules/` tests the edge detector (one-cycle pulses), the LED toggle, and the debouncer. In simulation the generics are reduced (`clk_freq => 1000, stable_time => 5`, i.e. 5 cycles) so the test runs quickly. Bounces shorter than 5 cycles are ignored and a stable press is accepted.

---

## Rule 7: keep combinational paths short

*Minimiser la longueur de la partie combinatoire pour maximiser la fréquence d'horloge*

If the propagation delay through the combinational logic is **too long**, the **maximum frequency** of the system is low. You then have to use a lower clock frequency, which slows everything down.

![Timing budget](../assets/ch4/timing-budget.svg)

| Symbol | Name | Meaning |
|---|---|---|
| $T_{clk}$ | clock period | time between two rising edges |
| $t_{su}$ | **setup time** | D must be **stable before** the edge for at least this time |
| $t_h$ | **hold time** | D must **stay stable after** the edge for at least this time |
| $t_{co}$ | **clock to output** | delay between the edge and the new Q |
| $t_{pd}$ | **propagation delay** | delay through the combinational logic |

For the data launched by D1 at an edge to be **captured correctly by D2 at the next edge**:

$$T_{clk} > t_{co} + t_{pd} + t_{su} \qquad\Longrightarrow\qquad F_{max} = \frac{1}{t_{co} + t_{su} + t_{pd}}$$

So the combinational part between D1 and D2 must have $t_{pd} < T_{clk} - t_{co} - t_{su}$.

### Example: same function, two structures

Assume $t_{co} = t_{su} = 1$ ns and each AND gate = 1 ns. Function: $f = a \cdot b \cdot c \cdot d$.

![Fmax examples](../assets/ch4/fmax-examples.svg)

| | Structure | Longest path $t_{pd}$ | $F_{max}$ | At 250 MHz? |
|---|---|:-:|:-:|:-:|
| Example 1 | chain: ((c·d)·b)·a | 3 ns | 1/(1+3+1) ns = **200 MHz** | ❌ doesn't work correctly |
| Example 2 | balanced tree: (a·b)·(c·d) | 2 ns | 1/(1+2+1) ns = **250 MHz** | ✅ works correctly |

> [!TIP]
> Reducing the **logic depth** (tree instead of chain), or inserting **registers** in the middle of long paths (**pipelining**, chapter 2), raises the maximum frequency. Quartus's **Timing Analyzer** reports $F_{max}$ and checks that every path meets the constraint (positive **slack**).

---

## ✅ Check yourself

<details markdown>
<summary><b>1. A variable in a clocked process is read before it's written. What hardware does it become?</b></summary>

A **register**: it must remember its value from the previous clock cycle.

</details>

<details markdown>
<summary><b>2. Why must you never write <code>if rising_edge(button)</code>?</b></summary>

The synthesizer would use `button` as a **clock**: a new clock domain, driven by a bouncing, asynchronous signal. Sample the button on the real clock and use an edge detector instead.

</details>

<details markdown>
<summary><b>3. $t_{co} = 1$ ns, $t_{su} = 2$ ns, the longest combinational path is 7 ns. What is Fmax?</b></summary>

$1 / (1 + 7 + 2)$ ns = 1/10 ns = **100 MHz**.

</details>
