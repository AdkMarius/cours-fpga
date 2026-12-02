# FPGA & VHDL: Course Summary

A beginner-friendly summary of the ESIEA module **"Conception de composants programmables et langage HDL"**.

## Reading order

| # | Page | Status |
|---|---|---|
| 0 | [Digital logic fundamentals: Boolean algebra, numbers, gates, hazards, flip-flops, counters](00-digital-logic/index.md) (prerequisites) | ✅ |
| 1 | [FPGA & VHDL introduction](01-fpga-intro.md) | ✅ |
| 2 | [VHDL basics: structure, concurrent statements, processes, simulation](02-vhdl-basics/index.md) | ✅ |
| 3 | [VHDL types: std_logic, numeric_std, conversions, arrays, memories](03-types/index.md) | ✅ |
| 4 | [Advanced: generics, generate, FSMs, synchronous design rules, VHDL-2008](04-advanced/index.md) | ✅ |
| 5 | [DE1-SoC board & interfacing: buttons, displays, GPIO, UART in VHDL](05-de1soc/index.md) | ✅ |
| – | [Tools: installation, ModelSim, Quartus Prime, programming the board](tools/index.md) | ✅ |
| – | [All the exercises](exercises.md) and [VHDL cheat sheet](cheatsheet.md) | ✅ |
| – | [Glossary FR ↔ EN](glossary.md) | ✅ |

## How each page is built

Every concept follows the same pattern:

1. **Intuition**: what it is and why it exists, in plain words.
2. **French term** in *italics*, so you recognise it in class and in the exam.
3. **Visual**: truth table, circuit, state diagram or timing diagram.
4. **VHDL code**, commented, with a runnable copy in `code/` (VHDL + testbench + `simu.do`).
5. **Hardware produced**: what the synthesizer turns the code into.
6. **Pitfalls** in ⚠️ boxes.
7. **Check yourself** questions, with the answers hidden in collapsible blocks.

## Running the examples

Every folder in `code/` contains a design, its testbench and a `simu.do` script:

```text
cd code/ch1/mux2
vsim -do simu.do                        # with the ModelSim GUI
vsim -c -do "do simu.do; quit -f"       # console only
```
