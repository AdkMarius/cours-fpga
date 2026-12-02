# ★ Chapter 4 summary

## Templates to copy

### Generic component + instantiation

```vhdl
entity comp is
   generic (N : integer := 8);
   port (...; Q : out std_logic_vector(N-1 downto 0));
end entity;

U1: entity work.comp generic map (N => 4) port map (...);
```

### `generate`

```vhdl
gen: for i in 0 to N-1 generate
   first: if i = 0 generate ... end generate;
   other: if i > 0 generate ... end generate;
end generate;
```

### FSM with synchronised outputs (the course style)

```vhdl
type StateType is (S0, S1, S2);
signal State : StateType;
...
process (clk, rst)
begin
   if rst = '1' then
      State <= S0;
      OUT1  <= '0';                      -- initialise every output
   elsif rising_edge(clk) then
      case State is
         when S0 =>
            if cond = '1' then
               State <= S1;
               OUT1  <= '1';             -- outputs of the DESTINATION state
            end if;
         when S1 => ...
         when S2 => ...
      end case;
   end if;
end process;
```

### Edge detector on a non-clock input

```vhdl
process (clk, rst_n)
begin
   if rst_n = '0' then Q1 <= '0'; Q2 <= '0';
   elsif rising_edge(clk) then Q1 <= input; Q2 <= Q1;
   end if;
end process;
rise <= Q1 and not Q2;
fall <= Q2 and not Q1;
```

## The rules to remember

1. **Generics** make one description serve many sizes. Write every size with N, `'range`, or `others`.
2. **`generate`** replicates hardware **outside processes**; the label is mandatory; `for` and `if` can be combined.
3. **Moore**: outputs depend on the state only. **Mealy**: on the state and the inputs. The **next state** always depends on both.
4. Combinational outputs bring **delay, glitches and transient states**. **Register the outputs** (synchronised outputs, one process).
5. A counter in an FSM: a **variable** is tested with the new value (`cnt = 10`), a **signal** with the old value (`cnt = 9`).
6. **No combinational loops**: a value can depend on itself only **through a register**.
7. **No latches**: cover every case.
8. **Signal in a clocked process = register.** A **variable** is a wire if written before read, and a register if read before written.
9. **Asynchronous reset** is cheaper on Cyclone V. Use `rising_edge(clk)` alone in its condition and test enables **inside** it.
10. **`rising_edge` only on the clock.** Detect other edges with two flip-flops, and debounce mechanical inputs.
11. $F_{max} = 1 / (t_{co} + t_{pd} + t_{su})$: shorten the longest combinational path (balanced trees, pipelining).
12. The course uses **VHDL-1993**. VHDL-2008 adds `process(all)`, `numeric_std_unsigned`, `/* */`, and richer literals.
