# 4.2 Finite state machines (FSM)

*Les machines à états finis*

## Combinational vs sequential systems

| **Combinational system** (*système combinatoire*) | **Sequential system** (*système séquentiel*) |
|---|---|
| The output at time *t* depends **only on the inputs at that instant** | The output at time *t* depends on the **sequence of inputs over time** |
| The output is a **function of the current inputs** | The system **moves from one state to another** depending on the inputs |
| No memory | To know the output you must know the **current state**, so the state must be **stored**, using **flip-flops** |

**Combinational example** with inputs a, b, c, d and output N:

![Combinational example](../assets/ch4/comb-example.svg)

**Sequential example** with input a and output N:

```mermaid
stateDiagram-v2
    direction TB
    [*] --> Etat0
    Etat0 : Etat0 / N=0
    Etat1 : Etat1 / N=1
    Etat2 : Etat2 / N=1
    Etat0 --> Etat0 : not a
    Etat0 --> Etat1 : a
    Etat1 --> Etat0 : not a
    Etat1 --> Etat2 : a
    Etat2 --> Etat2 : a
    Etat2 --> Etat0 : not a
```

N = 1 as soon as `a` has been 1 for at least one clock cycle, and it falls back to 0 as soon as `a` = 0. Same input value, different outputs depending on the **history**: that's what a state is for.

### Two kinds of sequential systems

- **Asynchronous**: can change its outputs and state **whenever an input changes**.
- **Synchronous**: changes state **only at fixed instants**, usually the **rising or falling edge of a clock**.

> [!NOTE]
> In this module, **we only consider synchronous state machines**.

### The state lives in flip-flops

- **The current state is given by the outputs of the flip-flops.**
- The flip-flops **keep the current state** (memorisation) for one clock cycle and **update it at the next clock edge**.

**Example: a modulo-4 counter**, with 4 states encoded on 2 flip-flops QB QA:

```mermaid
stateDiagram-v2
    direction LR
    S0 : 0 (QB QA = 00)
    S1 : 1 (01)
    S2 : 2 (10)
    S3 : 3 (11)
    S0 --> S1
    S1 --> S2
    S2 --> S3
    S3 --> S0
```

| Clock cycle | State | QB | QA |
|:-:|:-:|:-:|:-:|
| 1st | 0 | 0 | 0 |
| 2nd | 1 | 0 | 1 |
| 3rd | 2 | 1 | 0 |
| 4th | 3 | 1 | 1 |
| 5th | 0 | 0 | 0 |

![Modulo-4 counter waveform](../assets/ch4/mod4-wave.svg)

It is built from 2 D flip-flops: $D_A = \overline{Q_A}$ (QA toggles every cycle) and $D_B = Q_A \oplus Q_B$ (QB toggles when QA = 1).

### FSM with inputs and outputs

A state machine has **its own inputs and outputs**, in addition to the flip-flops that store the state.

```mermaid
stateDiagram-v2
    direction TB
    [*] --> Etat0
    Etat0 : Etat0 / S=0
    Etat1 : Etat1 / S=1
    Etat2 : Etat2 / S=1
    Etat0 --> Etat0 : not E
    Etat0 --> Etat1 : E
    Etat1 --> Etat0 : not E
    Etat1 --> Etat2 : E
    Etat2 --> Etat2 : E
    Etat2 --> Etat0 : not E
```

Input E, output S. The 3 states are implemented by 2 flip-flops Q0 and Q1, plus gates that compute the next state and the output.

---

## Moore vs Mealy

Every synchronous FSM has the same structure:

![FSM architecture](../assets/ch4/fsm-architecture.svg)

1. **Next-state logic** (*logique du prochain état*): combinational. It computes the **next state** (*état futur*) from the **current state** and the **inputs**.
2. **State register**: flip-flops that store the **current state** (*état courant*), updated at each clock edge.
3. **Output logic** (*logique de sortie*): combinational. It computes the outputs.

| | **Moore machine** | **Mealy machine** |
|---|---|---|
| Outputs depend on | **the current state only** | **the current state AND the inputs** (red path) |
| Outputs written | **inside the states** | **on the transitions** (`condition / outputs`) |

> [!IMPORTANT]
> **For both Moore and Mealy, the next state depends on the current state AND the inputs.** Only the outputs differ.

### Vocabulary of a state diagram

- **Actions** (*actions*): the output values, written in the state (Moore) or on the arrow (Mealy).
- **Conditional transition** (*transition conditionnelle*): an arrow with a condition, taken at the clock edge only if the condition is true.
- **Unconditional transition** (*transition inconditionnelle*): an arrow without a condition, taken **automatically at the next clock edge**.

### Example: Moore machine

Inputs: Reset, Start, Clk. States: Idle, Go1, Go2. Outputs: F, G.

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Idle : Reset = 1
    Idle : Idle / F=0, G=0
    Go1 : Go1 / F=1, G=0
    Go2 : Go2 / G=1, F=0
    Idle --> Go1 : Start = 1 (conditional)
    Go1 --> Go2 : (unconditional)
    Go2 --> Idle : (unconditional)
```

VHDL with **two processes**: one for the state register, one for the outputs.

```vhdl
LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY MOORE_FSM IS
   port (Reset, Clk, Start: in std_logic; F,G: out std_logic);
end entity;

architecture ARCH of MOORE_FSM is
   type StateType is (Idle, Go1, Go2);       -- enumerated type (chapter 3)
   Signal State : StateType;
begin

   next_state: process(clk, Reset)           -- SEQUENTIAL: the state register
   begin
      if Reset = '1' then
         State <= Idle;
      elsif Rising_edge(clk) then
         case State is
            when Idle =>
               if Start = '1' then
                  State <= Go1;
               end if;
            when Go1 =>
               State <= Go2;
            when Go2 =>
               State <= Idle;
         end case;
      end if;
   end process;

   output : process(state)                   -- COMBINATIONAL: outputs = f(state)
   begin
      F <= '0';                              -- default assignment: no latch
      G <= '0';
      if state = Go1 then
         F <= '1';
      elsif state = Go2 then
         G <= '1';
      end if;
   end process;

end architecture;
```

The RTL view shows a **`State` block** (Quartus recognises the state machine) with outputs Go1 and Go2. F comes from Go1, and G comes through a mux from Go2.

### Example: Mealy machine

The outputs are now **on the transitions**:

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Idle : Reset = 1
    Idle --> Go1 : Start = 1 / F=1, G=0
    Go1 --> Go2 : / G=1, F=0
    Go2 --> Idle : / G=0, F=0
```

Same state register process. Only the output process changes:

```vhdl
output : process(state, start)               -- Start is READ, so it is in the list
begin
   F <= '0';
   G <= '0';
   if State = Idle and Start='1' then        -- output on the transition Idle -> Go1
      F <= '1';
   elsif state = Go1 then                    -- output on the transition Go1 -> Go2
      G <= '1';
   end if;
end process;
```

RTL: an **AND gate** (State = Idle **and** Start) now drives F. That's the "input goes straight to the output" path.

| Clock period | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| State | Idle (Start = 1) | Go1 | Go2 | Idle |
| Moore F G | 0 0 | **1** 0 | 0 **1** | 0 0 |
| Mealy F G | **1** 0 | 0 **1** | 0 0 | 0 0 |

The Mealy outputs come **one cycle earlier**, as soon as the input is seen.

---

## The problems of combinational outputs

*Inconvénients des sorties combinatoires*

In both machines above, the outputs come out of **combinational logic**. That causes three problems.

### 1) Propagation delay

There is a **propagation delay** through the output logic between the change of the internal signals (state and/or inputs) and the update of the outputs. If the output must reach another system at a precise moment, this delay can **violate a timing constraint**.

### 2) Glitches

Different paths through the combinational logic have **different propagation delays**. This can create **short parasitic pulses (glitches)** on the outputs: **momentarily wrong logic values**. If the output drives a circuit sensitive to pulses, that circuit may take the glitch for a **real command**.

**Example** (*le problème de glitch*): a multiplexer $y = a\cdot\overline{s} + s\cdot b$ with a = b = 1, so y should **always be 1**.

![Glitch circuit](../assets/ch4/glitch-circuit.svg)

![Glitch waveform](../assets/ch4/glitch-wave.svg)

The change of `s` takes **longer to reach c** (through the inverter, then the AND) than to reach d (through the AND only). For a short time, both c and d are 0, so **y drops to 0**.

### 3) Transient states

When the state changes, its **bits don't all switch at exactly the same time**. Going from state `01` to state `10`, the register can briefly pass through `11` or `00`:

```text
01 → 11 → 10      or      01 → 00 → 10
     ↑ transient state         ↑ transient state
```

If the output `x` is `'1'` in states 01 and 10 but `'0'` in state 11, then `x`, which should stay at `'1'`, can **momentarily take the wrong value `'0'`**.

![Transient state](../assets/ch4/transient-wave.svg)

---

## The solution: synchronised outputs

*Les machines à sorties synchronisées*

Add **a register on the outputs**:

![FSM with synchronised outputs](../assets/ch4/fsm-sync-outputs.svg)

- The **next output values are computed** by combinational logic **before** the active clock edge.
- The outputs are **updated at the clock edge** by flip-flops.

| ✅ Advantages | ❌ Drawback |
|---|---|
| The outputs are **not exposed to the glitches** of the combinational logic | **One extra flip-flop per output bit** |
| All the outputs change **on the same clock edge** | |

### How it's written in this course

- **On the diagram**: as in a Moore machine, the outputs are written **inside the states**, because they depend only on the current state.
- **In VHDL**: the state change **and the output changes** are both written **in the transition conditions**. That way the outputs change **on the same clock edge** as the state.
- **One single process**, which is another advantage of synchronised outputs.
- The outputs are **initialised at reset**.
- You only write an output assignment when its **value changes** between two states (the register keeps the value otherwise).

```vhdl
LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY MOORE_FSM_SO IS
   port (Reset, Clk, Start: in std_logic; F,G: out std_logic);
end entity;

architecture ARCH of MOORE_FSM_SO is
   type StateType is (Idle, Go1, Go2);
   Signal State : StateType;
begin
   process(Clk, Reset)
   begin
      if Reset = '1' then
         State <= Idle;
         G <= '0';                 -- outputs initialised at reset
         F <= '0';
      elsif Rising_edge(Clk) then
         case State is
            when Idle =>
               if Start = '1' then
                  State <= Go1;
                  F <= '1';        -- outputs of the DESTINATION state (Go1: F=1)
               end if;
            when Go1 =>
               State <= Go2;
               G <= '1';           -- Go2: G=1, F=0
               F <= '0';
            when Go2 =>
               State <= Idle;
               G <= '0';           -- Idle: G=0 (F is already 0)
         end case;
      end if;
   end process;
end architecture;
```

> [!TIP]
> **How to read it.** In `when Idle => … State <= Go1; F <= '1';`, the outputs you write are **the values of the state you are going to**. At the clock edge, the state and the outputs change **together**.

RTL: the state block, two **selectors** (muxes) that choose the next values of F and G, and **two registers `F~reg0`, `G~reg0`** for the outputs.

---

## More complex outputs: a counter

*Cas de sorties plus complexes*

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Idle : Reset = 1
    Idle : Idle / cnt=0, S=0
    Go1 : Go1 / cnt=cnt+1, S=0
    Go2 : Go2 / S=1
    Idle --> Go1 : Start = 1
    Go1 --> Go2 : cnt = 10
    Go2 --> Idle
```

Two rules:

- A **simple binary output** (S going to 1, or `cnt` going back to 0) is written **directly in the transition condition**.
- An **action that repeats** on an output (incrementing `cnt` at every cycle) is written **directly in the state** where it must run.

### Version 1: counter as a variable

```vhdl
process(Clk, Reset)
   variable cnt: integer range 0 to 10;
begin
   if Reset = '1' then
      State <= Idle;
      S <= '0';
      cnt := 0;
   elsif Rising_edge(Clk) then
      case State is
         when Idle =>
            if Start = '1' then
               State <= Go1;
            end if;

         when Go1 =>
            cnt:=cnt+1;                 -- variable: updated NOW
            if(cnt=10) then             -- so it compares the NEW value
               State <= Go2;
               S <= '1';
            end if;

         when Go2 =>
            State <= Idle;
            S <= '0';
            cnt:=0;
      end case;
   end if;
end process;
```

### Version 2: counter as a signal

```vhdl
signal cnt: integer range 0 to 10;
...
         when Go1 =>
            cnt<=cnt+1;                 -- signal: updated at the END of the process
            if(cnt=9) then              -- so it compares the OLD value: 9, not 10!
               State <= Go2;
               S <= '1';
            end if;
```

> [!WARNING]
> **Same behaviour, different number.** With a **variable**, the test sees the incremented value, so you test `cnt = 10`. With a **signal**, the test sees the value from **before** the increment (delta delay, chapter 2), so you test `cnt = 9`. In both cases the machine stays **10 clock cycles in Go1**. The signal version also lets you see `cnt` in the ModelSim waveform (0, 1, 2 … 10, 0).

▶ Runnable: `code/ch4/02-fsm/fsm_tb.vhd` checks that both versions leave Go1 after exactly 10 cycles.

---

## 🏋️ Exercise: stopwatch controller

*Le séquenceur (contrôleur) d'un chronomètre (Watch Controller)*

A stopwatch has two buttons, **Start_Stop** (start/stop) and **Clear** (reset to 0). The **controller** drives the **stopwatch core** through two signals: `Cnt_en` (count enable) and `Cnt_clr` (clear the counter).

```mermaid
flowchart LR
    subgraph W["Stopwatch (chronomètre)"]
        C["Controller<br/>(FSM)"] -- "Cnt_en" --> K["Stopwatch core<br/>(counter)"]
        C -- "Cnt_clr" --> K
    end
    B1["Start_stop"] --> C
    B2["Clear"] --> C
    style C fill:#ffe1c4,color:#000,stroke:#b35c00
    style K fill:#d7e8f7,color:#000,stroke:#2457a6
```

```mermaid
stateDiagram-v2
    direction TB
    [*] --> Stopped
    Stopped : Stopped / Cnt_en=0, Cnt_clr=0
    Cleared : Cleared / Cnt_en=0, Cnt_clr=1
    Start : Start / Cnt_en=1, Cnt_clr=0
    Running : Running / Cnt_en=1, Cnt_clr=0
    Stop : Stop / Cnt_en=0, Cnt_clr=0
    Stopped --> Cleared : Clear=1
    Cleared --> Stopped : Clear=0
    Stopped --> Start : Start_stop=1
    Start --> Running : Start_stop=0
    Running --> Stop : Start_stop=1
    Stop --> Stopped : Start_stop=0
```

Why the **Start** and **Stop** states? A press lasts many clock cycles. These states **wait for the button to be released** (`Start_stop = 0`). Otherwise one long press would start and stop the stopwatch many times.

Complete the code:

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity WatchController is
port (  Clk : in STD_LOGIC;
        Rst : in STD_LOGIC;
        Start_Stop, Clear : in STD_LOGIC;
        Cnt_en, Cnt_clr : out STD_LOGIC);
end entity;

architecture RTL of WatchController is
type StateType is (Stopped, Start, Running, Stop, Cleared);
Signal State : StateType;
begin
process(Clk, Rst)
begin
   ...
end process;
end architecture;
```

<details markdown>
<summary><b>Solution</b></summary>

```vhdl
process(Clk, Rst)
begin
   if Rst = '1' then
      State <= Stopped;
      Cnt_en<='0';
      Cnt_Clr<='0';
   elsif Rising_edge(Clk) then
      case State is
      when Stopped => if Clear='1' then
                         State<=Cleared;
                         Cnt_Clr<='1';
                      elsif Start_Stop='1' then
                         State<=Start;
                         Cnt_en<='1';
                      end if;
      when Start =>
                      if Start_Stop='0' then
                         State<=Running;
                      end if;
      when Running =>
                      if Start_Stop='1' then
                         State<=Stop;
                         Cnt_en<='0';
                      end if;
      when Stop =>    if Start_Stop='0' then
                         State<=Stopped;
                      end if;
      when Cleared =>
                      if Clear='0' then
                         State<=Stopped;
                         Cnt_Clr<='0';
                      end if;
      end case;
   end if;
end process;
```

- Start → Running and Stop → Stopped don't change any output, so no output assignment is written for them.
- In Stopped, Clear is tested **first**, so it has **priority** over Start_Stop.

After **Analysis & Elaboration**, open **Tools → Netlist Viewers → State Machine Viewer** in Quartus. It draws the 5 states and lists every transition with its condition, for example *Stopped → Start: (!Clear).(Start_Stop)*. This is a good way to check your FSM.

</details>

▶ Runnable: `code/ch4/02-fsm/watch_controller.vhd`, tested in `fsm_tb.vhd` (start, hold the button, release, stop, clear).

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Moore or Mealy: which one reacts to an input in the same clock cycle?</b></summary>

**Mealy**: its outputs depend directly on the inputs. A Moore output only changes after the state has changed, at the next edge.

</details>

<details markdown>
<summary><b>2. Name the three problems of combinational outputs, and their common fix.</b></summary>

Propagation delay, glitches from unequal paths, and glitches from transient states. The fix is to **register the outputs** (synchronised outputs).

</details>

<details markdown>
<summary><b>3. In the synchronised-output style, which values do you assign to the outputs in <code>when Idle =&gt; if Start='1' then …</code>?</b></summary>

The output values of the **destination** state (Go1), because they take effect at the same edge as the transition.

</details>
