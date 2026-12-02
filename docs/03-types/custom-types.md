# 3.4 Your own types

## Defining new types (*définition des nouveaux types*)

An **enumerated type** is a list of names you choose. It's perfect for the **states of a state machine** (chapter 4):

```vhdl
type CODE is (A, B, C, D, E);
```

### Where can a type be declared?

| Where | Visible in | Example |
|---|---|---|
| In a **package** (separate file) | every design that does `use WORK.<package>.all;` | ports of an entity |
| In an **architecture** (before `begin`) | only that architecture | internal signals |
| In a **process** (before `begin`) | only that process | variables |

**In a package**, the only way to use a new type for **ports**:

```vhdl
-- file my_types.vhd
package MY_TYPES is
   type CODE is (A, B, C, D, E);
end package MY_TYPES;
```

```vhdl
-- file filter.vhd
use WORK.MY_TYPES.all;

entity FILTER is
   port( IP : in  CODE;
         OP : out CODE);
end entity FILTER;
```

```vhdl
-- in the design that instantiates FILTER
use WORK.MY_TYPES.all;
...
signal I, O : CODE;
...
U1: entity work.FILTER port map (IP => I, OP => O);
```

> [!NOTE]
> Compile the **package first**, before any file that uses it.

**In an architecture or a process**:

```vhdl
architecture arch of test_types is
   type type1 is (a,b,c);
   signal s1: type1;
begin ...

process(a,b)
   type state is (x,y,z);
   variable ss:state;
begin ...
```

## Subtypes (*les sous-types*)

A **subtype** is an existing type with a **restricted range**. It stays **compatible** with its base type.

```vhdl
-- defined in STD.STANDARD
type    INTEGER  is range -2**31+1 to 2**31-1;
subtype NATURAL  is INTEGER range 0 to 2**31-1;
subtype POSITIVE is INTEGER range 1 to 2**31-1;

-- user-defined subtypes
subtype SHORT is INTEGER range -128 to +127;
subtype LONG  is INTEGER range -2**15 to 2**15-1;
signal S: SHORT;
signal L: LONG;

-- anonymous subtype (no name)
variable I: INTEGER range 0 to 255;
```

<details markdown>
<summary><b>Question: are these assignments wrong?</b> <code>I := -1;</code> and <code>S &lt;= L;</code></summary>

- `I := -1;` **generates an error**, because −1 is outside the range 0 to 255.
- `S <= L;` **does not generate a compile error**, because `SHORT` and `LONG` are both based on `integer`. There is a **possible error during simulation** if L's value is outside −128…127 (a "value out of range" error).

</details>

### Subtypes and the size of the hardware

The synthesizer uses the range to decide **how many bits** to build:

| Declaration | Hardware |
|---|---|
| `subtype Byte is INTEGER range 0 to 255;` | **8 bits, unsigned** |
| `subtype Int8 is INTEGER range -128 to +127;` | **8 bits, signed** (two's complement) |
| `subtype Silly is INTEGER range 1000 to 1001;` | **10 bits, unsigned**: only 2 values, but 1001 needs 10 bits to be written ($2^{10} = 1024$) |
| `signal J: INTEGER;` | **32 bits**, two's complement |

## Concatenation (*l'opérateur de concaténation*)

`&` glues bits or vectors together. It works on single bits and vectors: `bit`, `std_logic`, `bit_vector`, `std_logic_vector`…

```vhdl
signal s1: bit_vector(0 to 1):="01";
signal s2: bit_vector(0 to 1):="10";
signal s3: bit_vector(0 to 3);
begin
process (s1,s2)
begin
   s3 <= s1 & s2;          -- s3 = "0110"
end process;
```

> [!WARNING]
> The size of the target must be **the sum of the sizes of the operands**: here 2 + 2 = 4.

Common hardware uses:

```vhdl
Q    <= Q(6 downto 0) & serial_in;   -- shift left, insert a new bit on the right
sum9 <= '0' & A;                     -- zero-extend 8 bits to 9 bits
X    <= A & B;                       -- join two buses
```

## Attributes (*les attributs*)

Attributes give **information about a type or a signal**, written with an apostrophe: `A'LENGTH`.

With these declarations:

```vhdl
signal  A    : STD_LOGIC_VECTOR(7 downto 0);
subtype SHORT is INTEGER range 0 to 15;
type    MODE  is (W, X, Y, Z);
```

**Array attributes** (use them whenever possible):

| Attribute | Value | Meaning |
|---|:-:|---|
| `A'LOW` | 0 | smallest index |
| `A'HIGH` | 7 | largest index |
| `A'LEFT` | 7 | leftmost index |
| `A'RIGHT` | 0 | rightmost index |
| `A'RANGE` | `7 downto 0` | the full range |
| `A'REVERSE_RANGE` | `0 to 7` | the range, reversed |
| `A'LENGTH` | 8 | number of elements |

**Type attributes** (avoid them in synthesis):

| | `SHORT` | `MODE` |
|---|:-:|:-:|
| `'LOW` | 0 | W |
| `'HIGH` | 15 | Z |
| `'LEFT` | 0 | W |
| `'RIGHT` | 15 | Z |

> [!NOTE]
> On a **vector** signal, `'LOW`/`'HIGH` and `'LEFT`/`'RIGHT` return **indexes**. On a scalar type, they return the minimum and maximum **values** of the type.

### Why `'RANGE` matters: generic code

```vhdl
process(A)
   variable V: STD_LOGIC;
begin
   V := '0';
   for I in 0 to 7 loop          -- not generic: breaks if A changes size
      V := V xor A(I);
   end loop;

   for I in A'RANGE loop         -- generic: follows A's declaration
      V := V xor A(I);
   end loop;
end process;
```

If you change A to 16 bits, the second loop adapts automatically.

## Aggregates (*les agrégats*)

Aggregates let you set **several elements at once**.

```vhdl
Type BCD6 is array (5 downto 0) of STD_LOGIC_VECTOR(3 downto 0);
variable V: BCD6;
variable A: STD_LOGIC_VECTOR(3 downto 0);
```

| Aggregate | Result |
|---|---|
| `V := (others => "0000");` | all 6 elements = `"0000"` |
| `V := ("1001", "1000", others => "0000");` | **positional**: V(5) = `"1001"`, V(4) = `"1000"`, the rest `"0000"` |
| `V := (3 => "0110", 1 => "1001", others => "0000");` | **named**: V(3) = `"0110"`, V(1) = `"1001"`, the rest `"0000"` |
| `A := (others => '1');` | `"1111"` |

> [!TIP]
> **`(others => '0')` is the most useful aggregate in VHDL.** It resets a vector **of any size** to zero: `Q <= (others => '0');`. It works even if you later change the width of Q.

## Qualified expressions (*les expressions qualifiées*)

A **qualified expression** states the type of an expression explicitly, with `type'(expression)`. You need it when **the type is ambiguous**.

**Example 1**: `case` on a concatenation.

```vhdl
port (A,B: in STD_LOGIC);

process(A, B)
begin
   case A & B is            -- ❌ illegal: what type is A & B?
      when "00" => ...
```

`A & B` could be a `std_logic_vector`, a `signed`, an `unsigned`… all arrays of `std_logic`. Solution:

```vhdl
process(A, B)
   subtype T is STD_LOGIC_VECTOR(0 to 1);
begin
   case T'(A & B) is        -- ✅ "A & B, as a T"
      when "00" => ...
```

**Example 2**: the same literal, two meanings.

```vhdl
variable N: INTEGER;
N := TO_INTEGER(UNSIGNED'("1111"));   -- N = 15
N := TO_INTEGER(SIGNED'("1111"));     -- N = -1
```

> [!NOTE]
> Watch the **apostrophe**. `UNSIGNED'("1111")` *says* "this literal is unsigned". `UNSIGNED(x)` *converts* x (a cast).

▶ Runnable: `code/ch3/03-types-demo/types_demo_tb.vhd` checks every value on this page with an `assert`.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. With <code>signal D : std_logic_vector(15 downto 0)</code>, what is <code>D'LENGTH</code>? <code>D'LEFT</code>?</b></summary>

16 and 15.

</details>

<details markdown>
<summary><b>2. Write a one-line reset of a 32-bit register R.</b></summary>

`R <= (others => '0');`

</details>

<details markdown>
<summary><b>3. <code>s1 = "10"</code>, <code>s2 = "011"</code>. What is <code>s2 &amp; s1</code>, and how big must the target be?</b></summary>

`"01110"`; 5 bits.

</details>
