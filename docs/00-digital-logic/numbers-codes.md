# 0.2 Numbers and codes

*Représentation des nombres, codage*

## Number bases (*systèmes de numération*)

A number written in base b, $A = a_{n-1}\dots a_1 a_0, a_{-1} a_{-2}\dots$, has the value

$$(A)_b = a_{n-1}b^{n-1} + \dots + a_1 b^1 + a_0 b^0 + a_{-1}b^{-1} + a_{-2}b^{-2} + \dots$$

Each digit $a_i$ is between 0 and b − 1, and the digit at position i has the **weight** $b^i$.

| Base | Name | Digits | Example |
|:-:|---|---|---|
| 10 | decimal | 0–9 | $(1596)_{10} = 1\cdot10^3 + 5\cdot10^2 + 9\cdot10 + 6$ |
| 2 | **binary** (*binaire naturel*) | 0, 1 | $(1011{,}01)_2 = 8+2+1+0.25 = 11.25$ |
| 16 | **hexadecimal** | 0–9, A=10 … F=15 | $(B7)_{16} = 11\cdot16 + 7 = 183$ |

- One binary digit is a **bit**. 8 bits make a **byte** (*octet*).
- The **MSB** (*Most Significant Bit*, *bit de poids fort*) is on the left; the **LSB** (*Least Significant Bit*, *poids faible*) is on the right, with weight $2^0$.

## Conversions

**To decimal**: just compute the sum of the weights.

**Decimal → base b: successive divisions.** The remainder of the division by b gives the **lowest** digit; continue with the quotient.

| Division | Remainder |
|---|:-:|
| 89 = 44 × 2 + **1** | 1 ← LSB |
| 44 = 22 × 2 + **0** | 0 |
| 22 = 11 × 2 + **0** | 0 |
| 11 = 5 × 2 + **1** | 1 |
| 5 = 2 × 2 + **1** | 1 |
| 2 = 1 × 2 + **0** | 0 |
| 1 = 0 × 2 + **1** | 1 ← MSB |

Read from bottom to top: $(89)_{10} = (1011001)_2$.

Alternative: subtract the largest powers of 2. 89 = 64 + 16 + 8 + 1, which gives the same result.

**Binary ↔ hexadecimal, directly**: group the bits **by 4**, starting from the right.

$$(1101\;1000\;0111)_2 = (D87)_{16} \qquad (BD9)_{16} = (1011\;1101\;1001)_2$$

---

## Negative numbers

On n bits there are $2^n$ combinations. How do we use them for negative numbers? Three possibilities, shown on **3 bits**:

| Value | **Sign + magnitude** | **1's complement** (*complément restreint*) | **2's complement** (*complément vrai*) |
|:-:|:-:|:-:|:-:|
| +3 | 011 | 011 | 011 |
| +2 | 010 | 010 | 010 |
| +1 | 001 | 001 | 001 |
| +0 | 000 | 000 | 000 |
| −0 | 100 | 111 | — |
| −1 | 101 | 110 | **111** |
| −2 | 110 | 101 | **110** |
| −3 | 111 | 100 | **101** |
| −4 | — | — | **100** |

1. **Sign + magnitude** (*bit de signe + valeur absolue*): the first bit is the sign (0 = +, 1 = −), the rest is the absolute value.
    - ❌ two zeros (000 and 100),
    - ❌ subtraction as a bitwise addition **doesn't work**: 001 (+1) + 110 (−2) = 111 (−3). Wrong!
2. **1's complement**: invert all the bits. $CR(x) + x = 2^n - 1$.
    - ❌ still two zeros, but subtraction becomes possible (you sometimes need to add 1).
3. **2's complement**: invert all the bits **and add 1**. $CV(x) = CR(x) + 1$, $CV(x) + x = 2^n$.
    - ✅ **one single zero**, so the free combination 100 represents **−4**,
    - ✅ **subtraction = addition**: $N - M = N + CV(M)$, ignoring the carry out.

> [!IMPORTANT]
> **2's complement is what every computer and every FPGA uses** for signed numbers (`signed` in VHDL, chapter 3). On n bits it covers $-2^{n-1}$ to $2^{n-1} - 1$.

### Subtraction in 2's complement

```text
  0 1 0  (+2)                 0 1 1  (+3)
+ 1 0 1  (-3)               + 1 1 1  (-1)
= 1 1 1  (-1)  correct      =1 0 1 0  (+2)  correct (the carry out is dropped)
```

### Overflow (*débordement*)

Whatever the representation, the result must **stay in the representable range** (−4 to +3 on 3 bits in 2's complement). Otherwise it is meaningless:

```text
  1 1 0  (-2)                 0 1 1  (+3)
+ 1 0 1  (-3)               + 0 1 0  (+2)
=1 0 1 1  (+3)  WRONG       = 1 0 1  (-3)  WRONG
```

> [!TIP]
> Overflow happens when **two numbers of the same sign** give a result of the **opposite sign**. In VHDL, add one bit to the result (`resize`) to avoid it.

---

## Codes

A **code** is an arbitrary correspondence between symbols and objects (numbers, letters…).

### Weighted codes (*codes pondérés*)

Each bit has a weight that depends on its position: natural binary, decimal, hexadecimal…

**BCD** (*Binary Coded Decimal*): each **decimal digit** is coded on **4 bits** separately.

$$(421)_{10} = (0100\;0010\;0001)_{BCD} \quad\text{but}\quad (110100101)_2 \text{ in natural binary}$$

A number with n decimal digits always takes 4n bits. BCD is used to drive **7-segment displays**: one digit per display.

### Non-weighted codes

**ASCII** (*American Standard Code for Information Interchange*): letters, digits and control characters on **7 bits** (128 symbols). In transmission the 8th bit is a **parity bit** or extends the table (accented letters: extended ASCII). Used for example in **UART** communication ([5.2](../05-de1soc/serial.md)).

**Gray code** (*code adjacent / cyclique*): **two consecutive values differ by only ONE bit**. When it also wraps around (15 → 0) it is **cyclic**.

| Decimal | Binary | **Gray** |
|:-:|:-:|:-:|
| 0 | 0000 | 0000 |
| 1 | 0001 | 0001 |
| 2 | 0010 | 0011 |
| 3 | 0011 | 0010 |
| 4 | 0100 | 0110 |
| 5 | 0101 | 0111 |
| 6 | 0110 | 0101 |
| 7 | 0111 | 0100 |
| 8 | 1000 | 1100 |
| 9 | 1001 | 1101 |
| 10 | 1010 | 1111 |
| 11 | 1011 | 1110 |
| 12 | 1100 | 1010 |
| 13 | 1101 | 1011 |
| 14 | 1110 | 1001 |
| 15 | 1111 | 1000 |

Why it matters: in binary, going from 7 (0111) to 8 (1000) changes **4 bits at once**. They never switch at exactly the same time, so for a moment the value can be anything: a **transient state**. In Gray code only one bit changes, so there is no wrong intermediate value. That is also why **Karnaugh maps** are ordered 00, 01, 11, 10.

Conversion formulas (used in `code/ch0/01-combinational/`):

$$g_{MSB} = b_{MSB}, \qquad g_i = b_{i+1} \oplus b_i$$

### Error-detecting codes (*codes détecteurs d'erreurs*)

**Parity bit** (*bit de parité*): add one bit so that the **total number of 1s is even**.

| Information | Parity bit |
|:-:|:-:|
| 1010 | 0 |
| 1000 | 1 |
| 1110 | 1 |

It detects any error on **one bit**, which is the most frequent case. (See the odd-parity VHDL example in [2.6](../02-vhdl-basics/delta-variables.md).)

**"p out of n" codes**: every symbol has exactly p ones among n bits, for example the **2-out-of-5** code for digits 0–9. A single-bit error changes the number of ones, so it is detected.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Convert 200 to binary and to hexadecimal.</b></summary>

200 = 128 + 64 + 8 = $(11001000)_2$ = $(C8)_{16}$.

</details>

<details markdown>
<summary><b>2. What is −5 on 8 bits in 2's complement?</b></summary>

+5 = 00000101 → invert: 11111010 → +1: **11111011**.

</details>

<details markdown>
<summary><b>3. On 4 bits in 2's complement, compute 6 + 3. Is there an overflow?</b></summary>

0110 + 0011 = 1001, which reads as −7. Two positive numbers gave a negative result: **overflow** (the range is −8 to +7).

</details>
