# 4. Advanced VHDL

*Aspects avancés en VHDL*

With chapters 2 and 3 you can describe any circuit. This chapter teaches you to describe circuits **well**: reusable, scalable, reliable, and fast.

| # | Page | You will learn |
|---|---|---|
| 4.1 | [Generics and `generate`](generics-generate.md) | parameterised components, replicating hardware in a loop or under a condition |
| 4.2 | [Finite state machines (FSM)](fsm.md) | Moore vs Mealy, glitches, synchronised outputs, outputs with a counter, the stopwatch exercise |
| 4.3 | [Rules for synchronous designs](sync-design-rules.md) | no combinational loops, no latches, counting flip-flops, resets, clock edges, edge detectors, debouncing, maximum frequency |
| 4.4 | [VHDL-2008](vhdl-2008.md) | what the newer standard simplifies |
| ★ | [Chapter summary](summary.md) | everything on one page |

## Runnable examples for this chapter

| Folder | What it shows |
|---|---|
| `code/ch4/01-generics-generate/` | generic counter instantiated as 4 and 6 bits, `for/if generate` register and shift register |
| `code/ch4/02-fsm/` | Moore, Mealy, synchronised-output and counter FSMs, plus the stopwatch controller, all checked cycle by cycle |
| `code/ch4/03-sync-rules/` | flip-flop counting exercises, edge styles, enable, edge detector, LED toggle, debouncer. `loop.do` shows an unstable combinational loop |
| `code/ch4/04-vhdl2008/` | `process(all)`, `numeric_std_unsigned`, new literals, `/* */` comments (compiled with `vcom -2008`) |
