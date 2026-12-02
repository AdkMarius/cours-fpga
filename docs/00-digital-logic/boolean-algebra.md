# 0.1 Boolean algebra and Karnaugh maps

*Algèbre de Boole*

## Logic variables and functions

A **logic variable** (*variable logique*, or binary variable) can only take **two values, 0 and 1**. Each value is linked to a physical quantity, for example a voltage:

| | **Positive logic** (*logique positive*) | Negative logic |
|---|---|---|
| 0 | low level (e.g. 0 V) | high level |
| 1 | high level (e.g. 5 V in TTL, 3.3 V on our FPGA) | low level |

We always use **positive logic**.

A **logic function** $F(x_1, \dots, x_n)$ gives a value 0 or 1 for each combination of its n inputs. There are $2^n$ combinations, and the function is fully defined by listing its value for each one: that list is the **truth table** (*table de vérité*).

- Going from a circuit to its truth table is **analysis**.
- Going from a truth table to a circuit is **synthesis**, which is exactly what Quartus does with your VHDL.

## The three basic functions

| Function | Notation | Truth table (x y → F) | Key relations |
|---|---|---|---|
| **NOT** (*NON*, complement) | $F = \overline{x}$ | 0 → 1, 1 → 0 | $\overline{\overline{x}} = x$ |
| **OR** (*OU*, logical sum) | $F = x + y$ | 00→0, 01→1, 10→1, 11→1 | $x+0=x$, $x+1=1$, $x+x=x$, $x+\overline{x}=1$ |
| **AND** (*ET*, logical product) | $F = x \cdot y$ | 00→0, 01→0, 10→0, 11→1 | $x\cdot 0=0$, $x\cdot 1=x$, $x\cdot x=x$, $x\cdot\overline{x}=0$ |

- OR is 1 if **at least one** input is 1.
- AND is 1 only if **all** inputs are 1.

## Properties

1. AND and OR are **commutative**: $x\cdot y = y \cdot x$, $x + y = y + x$.
2. They are **distributive over each other**:

    $$x\cdot(y+z) = x\cdot y + x\cdot z \qquad\qquad x + y\cdot z = (x+y)\cdot(x+z)$$

    The second one has **no equivalent in ordinary algebra**: get used to it.
3. **Priority** (highest first): **NOT, AND, OR**. So $x + y\cdot z$ means $x + (y \cdot z)$.

> [!WARNING]
> In **VHDL** there is no priority between `and` and `or`: you must write the parentheses (see [2.2](../02-vhdl-basics/signals-operators.md)).

## De Morgan's theorem (*théorème de De Morgan*)

$$\overline{x\cdot y} = \overline{x} + \overline{y} \qquad\qquad \overline{x + y} = \overline{x}\cdot\overline{y}$$

General rule: to complement any expression, **complement every variable and swap `+` and `·`**.

| x | y | $\overline{x\cdot y}$ | $\overline{x}+\overline{y}$ |
|:-:|:-:|:-:|:-:|
| 0 | 0 | 1 | 1 |
| 0 | 1 | 1 | 1 |
| 1 | 0 | 1 | 1 |
| 1 | 1 | 0 | 0 |

## Useful relations

| Relation | Name |
|---|---|
| $x + x\cdot y = x$ | absorption |
| $x + \overline{x}\cdot y = x + y$ | |
| $x\cdot(x+y) = x$ | absorption |
| $x\cdot(\overline{x}+y) = x\cdot y$ | |
| $x\cdot A + \overline{x}\cdot B + A\cdot B = x\cdot A + \overline{x}\cdot B$ | **consensus** |
| $(x+A)(\overline{x}+B)(A+B) = (x+A)(\overline{x}+B)$ | consensus (dual) |

The term $A\cdot B$ in the consensus relation is **redundant** for the logic value, but you will see in [0.3](combinational.md#hazards-aleas) that it is exactly what removes **hazards**.

## Canonical forms (*formes canoniques*)

1. **Sum of products** (*somme de produits*): $F = x\cdot y + \overline{y}\cdot A + x\cdot B$
2. **Product of sums** (*produit de sommes*): $F = (x+A)\cdot(B+\overline{A}+x)\cdot(B+y)$

**From a truth table to a sum of products**: write one product term for each row where F = 1, then OR them together.

| x | y | F |
|:-:|:-:|:-:|
| 0 | 0 | 0 |
| 1 | 0 | **1** → $x\cdot\overline{y}$ |
| 0 | 1 | **1** → $\overline{x}\cdot y$ |
| 1 | 1 | 0 |

$$F = x\cdot\overline{y} + \overline{x}\cdot y = x \oplus y$$

> [!TIP]
> This is how a **PAL** (programmable AND + fixed OR, chapter 1) implements any function.

---

## Simplification with Karnaugh maps

*Tables de Karnaugh*

Simplifying means reducing an expression to **as few terms as possible, each with as few variables as possible**. The basic identity is:

$$A\cdot x + A\cdot\overline{x} = A$$

### What is a Karnaugh map?

A **truth table drawn as a grid** where **two neighbouring cells differ by only one variable**. The rows and columns therefore follow the **Gray order** 00, 01, **11**, 10, not 00, 01, 10, 11.

Example with 4 variables (columns xy, rows zt):

| zt \ xy | 00 | 01 | 11 | 10 |
|:-:|:-:|:-:|:-:|:-:|
| **00** | | | | |
| **01** | | | | |
| **11** | | | | |
| **10** | | | | |

> [!IMPORTANT]
> The map **wraps around**: the first and last columns are neighbours, and so are the top and bottom rows. Imagine it rolled into a tube in both directions (a torus). The **four corners** are neighbours too.

### The method

1. Group the cells containing **1** into rectangles of **1, 2, 4, 8 or 16** cells, **as large and as few as possible**. A cell can belong to several groups.
2. Translate each group into a **product**: keep only the variables that **don't change** inside the group.
3. **OR** all the products.

Tips:

- **Start with the most isolated 1s** to avoid useless groups.
- Sometimes it is faster to group the **0s** to get $\overline{F}$, then complement.
- A cell marked **Φ** (or X, "don't care", *indifférent*) is a combination that never happens. Treat it as **1 if it helps** make a bigger group, otherwise as 0.

### Example 1: 2 variables

| y \ x | 0 | 1 |
|:-:|:-:|:-:|
| **0** | 0 | **1** |
| **1** | **1** | **1** |

- Vertical group (column x = 1) → $x$
- Horizontal group (row y = 1) → $y$

$$F_1 = x + y$$

Without simplification: $F_1 = x\overline{y} + \overline{x}y + xy$. A bad grouping would give the more complicated $F_1 = \overline{x}\cdot y + x$.

### Example 2: the four corners

| zt \ xy | 00 | 01 | 11 | 10 |
|:-:|:-:|:-:|:-:|:-:|
| **00** | **1** | 0 | 0 | **1** |
| **01** | 0 | 0 | 1 | 0 |
| **11** | 0 | 1 | 1 | 0 |
| **10** | **1** | 1 | 1 | **1** |

- The 4 **corners** form a group: y = 0 and t = 0 → $\overline{y}\cdot\overline{t}$
- The central square (xy ∈ {01, 11}, zt ∈ {11, 10}) → $y\cdot z$
- The small vertical group (xy = 11, zt ∈ {01, 11}) → $x\cdot y\cdot t$

$$F_3 = \overline{y}\cdot\overline{t} + y\cdot z + x\cdot y\cdot t$$

### Example 3: with "don't care" values

F5 is only defined for 10 of the 16 combinations (xyzt): it is 1 for 0000, 0011, 0101, 0111, 1011 and 0 for 0010, 0110, 1100, 1101, 1001. The other 6 combinations are Φ.

| zt \ xy | 00 | 01 | 11 | 10 |
|:-:|:-:|:-:|:-:|:-:|
| **00** | 1 | Φ | 0 | Φ |
| **01** | Φ | 1 | 0 | 0 |
| **11** | 1 | 1 | Φ | 1 |
| **10** | 0 | 0 | Φ | Φ |

Choosing three Φ = 1 (0001, 0100, 1111) and the other three Φ = 0 gives just two groups:

- the square x = 0, z = 0 (columns 00/01, rows 00/01) → $\overline{x}\cdot\overline{z}$
- the row zt = 11 → $z\cdot t$

$$F_5 = \overline{x}\cdot\overline{z} + z\cdot t$$

> [!TIP]
> In VHDL, the "don't care" value is `'-'` (see [2.3](../02-vhdl-basics/concurrent.md)). It gives the synthesizer the same freedom.

---

## 🏋️ Exercises

**Exercise 1.** Prove $x + \overline{x}\cdot y = x + y$ with the rules of Boolean algebra.

<details markdown>
<summary><b>Solution</b></summary>

Use the distributivity of OR over AND: $x + \overline{x}\cdot y = (x+\overline{x})\cdot(x+y) = 1\cdot(x+y) = x+y$.

</details>

**Exercise 2.** Simplify G given by its truth table: G = 1 for xyz = 000, 001, 100, 101, and 0 otherwise.

<details markdown>
<summary><b>Solution</b></summary>

$G = \overline{x}\,\overline{y}\,\overline{z} + \overline{x}\,\overline{y}\,z + x\,\overline{y}\,\overline{z} + x\,\overline{y}\,z = \overline{x}\,\overline{y}(\overline{z}+z) + x\,\overline{y}(\overline{z}+z) = \overline{y}(\overline{x}+x) = \overline{y}$

G only depends on y.

</details>

**Exercise 3.** Simplify $f_1 = a\cdot\overline{b} + a\cdot b\cdot\overline{d} + a\cdot b\cdot\overline{c}\cdot d$ with a Karnaugh map.

<details markdown>
<summary><b>Solution</b></summary>

| cd \ ab | 00 | 01 | 11 | 10 |
|:-:|:-:|:-:|:-:|:-:|
| **00** | 0 | 0 | 1 | 1 |
| **01** | 0 | 0 | 1 | 1 |
| **11** | 0 | 0 | 0 | 1 |
| **10** | 0 | 0 | 1 | 1 |

- $a\overline{b}$ fills column 10.
- $ab\overline{d}$ gives rows 00 and 10 of column 11.
- $ab\overline{c}d$ gives row 01 of column 11.

Groups: column 10 → $a\overline{b}$; rows 00+10 of columns 11 and 10 → $a\overline{d}$; rows 00+01 of columns 11 and 10 → $a\overline{c}$.

$$f_1 = a\cdot\overline{b} + a\cdot\overline{c} + a\cdot\overline{d} = a\cdot(\overline{b}+\overline{c}+\overline{d}) = a\cdot\overline{b\,c\,d}$$

</details>
