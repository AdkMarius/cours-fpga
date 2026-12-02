# 3. VHDL types

*Les types en VHDL*

VHDL is a **strongly typed** language: every signal, variable and constant has a type, and you **cannot mix types** without an explicit conversion. Even `std_logic_vector + std_logic_vector` doesn't compile until you choose how to interpret the bits.

This chapter explains which types exist, which ones to use for hardware, and how to convert between them.

| # | Page | You will learn |
|---|---|---|
| 3.1 | [Standard types](standard-types.md) | `bit`, `boolean`, `integer`, `natural`, `real`, `bit_vector`, `string`, writing literals |
| 3.2 | [`std_logic` and `std_logic_vector`](std-logic.md) | the 9 values, resolved types, tri-state buses, default values, comparisons |
| 3.3 | [Arithmetic with `numeric_std`](numeric-std.md) | `signed`, `unsigned`, conversions, the 4 exercises, deprecated packages |
| 3.4 | [Your own types](custom-types.md) | enumerations, packages, subtypes, attributes, aggregates, concatenation, qualified expressions |
| 3.5 | [Arrays and memories](arrays-memory.md) | array types, describing a RAM, `inout` ports |
| ★ | [Chapter summary](summary.md) | everything on one page |

## The family tree of VHDL types

```mermaid
flowchart TD
    T["Data types"] --> S["<b>Scalar</b><br/>one value"]
    T --> A["<b>Array</b><br/>several values of the same type"]
    T --> E["<b>Enumerated</b><br/>a list of names"]
    T --> C["<b>Composite</b>"]
    S --> s1["integer · natural · positive"]
    S --> s2["real (not synthesizable)"]
    S --> s3["boolean · bit · character"]
    S --> s4["physical (time: ns, ps…)"]
    S --> s5["std_logic · std_ulogic"]
    A --> a1["bit_vector · string"]
    A --> a2["std_logic_vector · std_ulogic_vector"]
    A --> a3["signed · unsigned"]
    E --> e1["user-defined:<br/>type state is (IDLE, RUN, STOP)"]
    C --> c1["array · array of array"]
    C --> c2["record"]
    style S fill:#d7e8f7,color:#000,stroke:#2457a6
    style A fill:#d7e8f7,color:#000,stroke:#2457a6
    style E fill:#d7e8f7,color:#000,stroke:#2457a6
    style C fill:#d7e8f7,color:#000,stroke:#2457a6
```

## Which package defines what?

| Package | How to use it | Main types and operators |
|---|---|---|
| `std.standard` | **included by default**, nothing to write | `bit`, `boolean`, `integer`, `natural`, `positive`, `real`, `character`, `bit_vector`, `string`, `time` |
| `ieee.std_logic_1164` | `library ieee; use ieee.std_logic_1164.all;` | `std_logic`, `std_logic_vector`, logic operators, `rising_edge` |
| `ieee.numeric_std` | `use ieee.numeric_std.all;` | `signed`, `unsigned`, `+ - * /…`, `to_integer`, `to_unsigned`, `to_signed` |

> [!TIP]
> **The standard header for a design with arithmetic**:
>
> ```vhdl
> library ieee;
> use ieee.std_logic_1164.all;
> use ieee.numeric_std.all;
> ```

## Runnable examples for this chapter

| Folder | What it shows |
|---|---|
| `code/ch3/01-tristate/` | two tri-state buffers on one bus, with the full 13-row table including the `'X'` conflicts |
| `code/ch3/02-numeric-std/` | exercises 1–4: adders with conversions, 8-to-1 mux with `to_integer` |
| `code/ch3/03-types-demo/` | each claim of this chapter checked with an `assert` (literals, defaults, comparisons, attributes, aggregates…) |
| `code/ch3/04-memory/` | dual-port RAM and single-port RAM with an `inout` bus |
