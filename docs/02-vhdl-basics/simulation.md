# 2.7 Simulation and testbenches

*La simulation*

## What is simulation?

**Simulation** means applying values to the inputs of the component and **checking that its outputs match the expected result**.

```mermaid
flowchart LR
    I["Apply values<br/>to the inputs"] --> E["VHDL entity<br/>to simulate"]
    E --> O["Check the<br/>output values"]
    style E fill:#4a7fd4,color:#fff,stroke:#2457a6
```

**Advantages**

- You can watch **every signal, external and internal**, which makes bugs much easier to find.
- You don't need to go through **synthesis, place & route and programming**, which take a long time for big designs.

In this module we use **pre-synthesis simulation** (ModelSim). The simulator turns the VHDL into a generic RTL circuit, not yet mapped onto the FPGA's resources, which is enough to check the **functionality** as early as possible.

## Non-synthesizable statements (*instructions non-synthétisables*)

Some statements **cannot be synthesized** and are only for simulation. Non-synthesizable processes are used to:

- describe a **model**,
- write **testbenches** (*bancs de test*).

They have **no sensitivity list** and use **`wait`** statements to pace themselves. There are 4 forms, which can be combined:

| Form | Meaning | Example |
|---|---|---|
| `wait on` signals; | wait until one of these signals changes | `wait on A, B, C, D;` |
| `wait for` duration; | wait for some time | `wait for 100 ns;` |
| `wait until` condition; | wait until the condition becomes true | `wait until rst = '1';` |
| `wait;` | **wait forever** (stop this process) | `wait;` |

> [!IMPORTANT]
> **At every `wait`, the signals are updated.** That's why a testbench can do `A <= '1'; wait for 10 ns;` and see the effect. A process **without** `wait` only updates its signals at its end.

## The testbench (*le banc de test*)

You *could* set the input values by hand in the simulator's GUI, but it's much more practical to write a **VHDL module that acts as the testbench**.

```mermaid
flowchart LR
    subgraph TB["Testbench (banc de test) — no ports"]
        S["Stimulus process<br/>(processus de stimuli)"] -->|inputs| U["UUT<br/>Unit Under Test"]
        U -->|outputs| V["Verification process<br/>(optional)"]
    end
    style U fill:#c9e6df,color:#000,stroke:#2e7d32
    style S fill:#d7e8f7,color:#000,stroke:#2457a6
    style V fill:#d7e8f7,color:#000,stroke:#2457a6
```

A testbench:

- is an entity **with no ports** (it is the whole "world"),
- **instantiates** the module under test (**UUT**, *Unit Under Test*),
- contains **non-synthesizable processes** with `wait` statements:
    - **stimulus processes** give values to the UUT's inputs, using mostly assignments and `wait`s,
    - **verification processes** read the UUT's outputs and check them against the expected values for those inputs.

### Full example: testing the shift register

The unit under test is the [shift register](processes.md#loops-for-and-while) from the previous page.

```vhdl
library ieee;
use ieee.std_logic_1164.all;

entity shift_tb is
end entity;                                   -- no ports!

architecture arch of shift_tb is
   -- (1) signals to connect to the UUT + other signals for the testbench
   signal clk, rst, s_in, s_out : std_logic;
   signal stop : boolean := False;
begin
   -- (2) instantiate the entity to simulate, connect the testbench's signals
   shift: entity work.registre_decalage
      port map (clk=>clk, rst=>rst, serial_in=>s_in, serial_out=>s_out);

   -- (3) clock generator: non-synthesizable process
   ClockGenerator: process
   begin
      while not Stop loop
         Clk <= '0';
         wait for 5 NS;
         Clk <= '1';
         wait for 5 NS;
      end loop;
      wait;                                   -- infinite wait once stop = true
   end process;

   -- (4) stimuli
   stimuli: process
   begin
      rst<='0';
      wait for 2 ns;
      rst<='1';                               -- reset pulse
      wait for 2 ns;
      rst<='0';
      s_in<='0';
      wait for 6 ns;
      s_in <='1';
      wait for 10 ns;
      s_in <='1';
      wait for 10 ns;
      s_in <='0';
      wait for 10 ns;
      s_in <='1';
      wait for 50 ns;
      stop<=true;                             -- stops the clock generator
      wait;
   end process;
end architecture;
```

1. **Signals**: one per UUT port, plus `stop`, used to end the simulation.
2. **Instantiation** of the UUT with `port map`.
3. **Clock generator**: a 10 ns period (5 ns low, 5 ns high) while `stop` is false. Then `wait;` blocks it forever.
4. **Stimuli**: after the reset, send the values 0, 1, 1, 0, 1 to the input through `s_in`.

What you see in ModelSim:

![shift register testbench](../assets/ch2/shift-wave.svg)

- The reset pulse sets Q1, Q2, Q3 and the output to 0.
- **Each value of `s_in` reaches `s_out` after 3 clock cycles of shifting.**

## Verification statements (*instructions de vérification*)

Checking a long simulation by eye is slow and error-prone. **`assert`** lets the testbench check itself:

```vhdl
ASSERT condition REPORT "message" SEVERITY level;
```

- If the condition is **false**, the message is printed. If it is true, **nothing** is printed.
- Levels:

| Severity | Effect |
|---|---|
| `note` | information |
| `warning` | prints a warning |
| `error` | prints an error |
| `failure` | prints an error **and stops the simulation** |

```vhdl
-- force a message (always printed)
ASSERT FALSE REPORT "Toujours à l'écran" SEVERITY note;
REPORT "Toujours à l'écran" SEVERITY note;          -- same thing, shorter

-- test in a sequential context
ASSERT s = '1' REPORT "la sortie vaut '0' et ce n'est pas normal" SEVERITY warning;
ASSERT s = '1' REPORT "la sortie vaut '0' et ce n'est pas normal" SEVERITY failure;
```

Applied to the shift register:

```vhdl
   s_in <='0';
   wait for 10 ns;
   assert s_out='0' report "s_out devrait être à zéro à ce stade" severity warning;
   s_in <='1';
   wait for 10 ns;
   assert s_out='1' report "s_out devrait être à un à ce stade" severity warning;
   ...
```

- **If everything works, no message appears** in the ModelSim *Transcript* console.
- If a check fails:

```text
# ** Warning: s_out devrait être à un à ce stade
#    Time: 70 ns  Iteration: 0  Instance: /shift_tb
```

The message tells you **when** (70 ns) and **where** (`/shift_tb`) the problem happened.

> [!TIP]
> Every testbench in this repo's `code/` folder uses `assert`. If you run one and only see `"... finished"`, everything passed.

---

## Delays in simulation (*utilisation des délais*)

### Method 1: `wait for`

```vhdl
ResetGenerator: process
begin
   rst <= '0';
   wait for 2 ns;
   rst <= '1';
   wait for 2 ns;
   rst <= '0';
   wait;
end process;
```

It is cleaner to put the reset in **its own process**, separate from the clock and the stimuli. All the processes run in parallel.

### Method 2: `after`

The same reset in one line:

```vhdl
ResetGenerator: process
begin
   rst <= '0', '1' after 2 ns, '0' after 4 ns;
   wait;
end process;
```

`after` schedules a list of future values. The times are counted **from the moment of the assignment** (not one after the other).

> [!WARNING]
> **Beware of successive assignments not separated by a `wait`:**
>
> ```vhdl
> ResetGenerator: process
> begin
>    rst <= '0';
>    rst <= '1' after 2 ns;
>    rst <= '0' after 4 ns;
>    wait;
> end process;
> ```
>
> A signal only takes its value at the end of the process or at a `wait`, and each new assignment **replaces** the pending ones. So **the first two assignments are ignored**: `rst` stays **undefined (U) until 4 ns**, then becomes 0. It never goes to 1.
> ✅ Use one assignment with a list of values (`'0', '1' after 2 ns, '0' after 4 ns`), or separate the steps with `wait`.

## Processes that loop forever (*processus en boucle infinie*)

> **A process without a sensitivity list runs in a loop if it doesn't contain the infinite wait `wait;`.**

```vhdl
-- ✅ stops: blocked on "wait;" after stop = true
ClockGenerator: process
begin
   while not Stop loop
      Clk <= '0'; wait for 5 NS;
      Clk <= '1'; wait for 5 NS;
   end loop;
   wait;
end process;

-- ❌ never stops: when it reaches the end it starts again from the top
ClockGenerator: process
begin
   Clk <= '0'; wait for 5 NS;
   Clk <= '1'; wait for 5 NS;
end process;
```

With the second version, **Run -All** advances forever and you have to interrupt it (Simulate → Break).

## Using the infinite wait (*utilisation de l'attente infinie*)

- It is good practice to put **`wait;` at the end of every testbench process**.
- Then you don't need to step through the simulation: **Run -All** runs the scenario **exactly once** and stops by itself.
- Without `wait;`, Run -All runs in a loop and you need to stop it to look at the result.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Why does a testbench entity have no ports?</b></summary>

It is the top of the simulation: it creates all the signals itself and drives the UUT. Nothing is outside it.

</details>

<details markdown>
<summary><b>2. Which <code>severity</code> stops the simulation?</b></summary>

`failure`.

</details>

<details markdown>
<summary><b>3. Is <code>wait for 10 ns;</code> allowed in a process that has a sensitivity list?</b></summary>

No. A process has **either** a sensitivity list **or** `wait` statements, never both.

</details>
