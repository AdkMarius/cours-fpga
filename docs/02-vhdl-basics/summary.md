# ★ Chapter 2 summary

## Statements seen in this chapter (*résumé des instructions*)

### Concurrent statements (in the architecture, outside processes)

| Statement | Example |
|---|---|
| Unconditional signal assignment | `Y <= (not (A and B)) or (B and not C);` |
| Conditional signal assignment | `Y <= A when (B='0') else (not A) when (B='1') else '0';` |
| Selected signal assignment | `with B select Y <= A when '0', (not A) when '1', '0' when others;` |
| Component instantiation | `ANDOR1: entity work.ANDOR port map (J,K,L,S);` |
| Process | `process (A, B, C) … end process;` |

### Sequential statements (inside a process)

| Statement | Example | Synthesizable? |
|---|---|:-:|
| Variable assignment | `V := A and B;` | ✅ |
| Signal assignment | `F <= not V;` | ✅ |
| `if` | `if (B='0') then Y <= A; else Y <= '0'; end if;` | ✅ |
| `case` | `case SEL is when "00" => F <= A and B; … end case;` | ✅ |
| `for` / `while` loop | `for i in 1 to 3 loop Q(i) <= '0'; end loop;` | ✅ if the number of iterations is known |
| `wait` | `wait for 2 ns;` `wait;` | ❌ simulation only |

### Conditional assignments: concurrent ↔ sequential

| Concurrent (outside a process) | Sequential (inside a process) |
|---|---|
| `Y <= A when (B='0') else '0';` | `if (B='0') then Y <= A; else Y <= '0'; end if;` |
| `with SEL select F <= … when "00", … when others;` | `case SEL is when "00" => … when others => … end case;` |

## Assignment operators (*résumé des opérateurs d'affectation*)

| Operator | Used for |
|---|---|
| `<=` | **signal** assignment, both concurrent and sequential |
| `:=` | **variable** assignment, and **initialisation** of signals, variables and constants |

```vhdl
signal t : std_logic := '1';            -- initialise a signal
constant N : integer := 4;              -- constant
variable stop : boolean := false;       -- initialise a variable
V := A and B;                           -- assign a variable
Y <= A;                                 -- assign a signal
```

## The 10 rules to remember

1. An entity is the **interface**, an architecture is the **content**. **No `;` after the last port.**
2. Concurrent statements run **in parallel**; their order doesn't matter.
3. `when…else` gives a **priority chain** of muxes; `with…select` gives **one mux**. Always end with `else` / `when others`.
4. `std_logic` has 9 values, which is why `when others` is required.
5. A combinational process must list **every signal it reads** in its sensitivity list.
6. Assign every output in **every case** (or use a **default assignment**), otherwise you get a **latch**.
7. Synchronous process: list **clk (+ async rst) only**, and use the `if rst … elsif rising_edge(clk)` template.
8. Each signal assigned under `rising_edge` becomes **one flip-flop**, so chained assignments give a **pipeline**.
9. **Signals update at the end of the process (delta delay); variables update immediately.**
10. A testbench has **no ports**, **instantiates the UUT**, uses `wait` / `after` / `assert`, and every process ends with **`wait;`**.

## Resources (*ressources sur le VHDL*)

- [vhdl33.free.fr](http://vhdl33.free.fr/): VHDL course and examples (French)
- [opencores.org](http://www.opencores.org/): open-source RTL components (IPs)
- [freemodelfoundry.com](http://www.freemodelfoundry.com/): behavioural models for simulation
