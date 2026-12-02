# ★ Chapter 3 summary

## Which type for what?

| You need… | Use | Package |
|---|---|---|
| a single wire | `std_logic` | `std_logic_1164` |
| a bus / bunch of bits | `std_logic_vector(N-1 downto 0)` | `std_logic_1164` |
| a number you compute with (≥ 0) | `unsigned(N-1 downto 0)` | `numeric_std` |
| a number you compute with (can be < 0) | `signed(N-1 downto 0)` | `numeric_std` |
| a counter / index | `integer range 0 to MAX` | `std.standard` |
| a condition | `boolean` | `std.standard` |
| the states of a state machine | `type state is (S0, S1, …);` | your own |
| a memory | `type Ram is array (0 to D-1) of std_logic_vector(W-1 downto 0);` | your own |

## Conversions cheat sheet

```vhdl
-- SLV  <-> unsigned/signed : CAST (just name the type)
U   := unsigned(SLV);         S   := signed(SLV);
SLV := std_logic_vector(U);   SLV := std_logic_vector(S);

-- integer <-> unsigned/signed : FUNCTION (give the size when going to vector)
I := to_integer(U);           U := to_unsigned(I, N);
I := to_integer(S);           S := to_signed(I, N);

-- SLV <-> integer : 2 steps (no direct conversion)
I   := to_integer(unsigned(SLV));
SLV := std_logic_vector(to_unsigned(I, N));
```

## The 10 rules to remember

1. VHDL is **strongly typed**: no mixing of types without conversion.
2. `std_logic` has **9 values**. `'U'` = never assigned, `'X'` = conflict.
3. `std_logic` is **resolved**, so it can have several drivers (tri-state buses). Never enable two drivers at once.
4. Default value = **leftmost value of the type** (`'U'` for `std_logic`). On the board, **initialise with a reset**.
5. Comparing `std_logic_vector`s is **lexicographic**, not numeric. Use `unsigned`/`signed` to compare numbers.
6. **No arithmetic on `std_logic_vector`**: `use ieee.numeric_std.all;` and convert.
7. Casts between SLV/signed/unsigned; **functions** (`to_integer`, `to_unsigned(x, N)`, `to_signed(x, N)`) with integers.
8. **Never** use `std_logic_arith`, `std_logic_unsigned` or `std_logic_signed` (not standard).
9. Give integers a **range** so the hardware isn't 32 bits. Use `'RANGE`, `'LENGTH`, `(others => '0')` to write size-independent code.
10. An **array of vectors is a memory**; follow the standard RAM templates so that Quartus infers a real RAM block.
