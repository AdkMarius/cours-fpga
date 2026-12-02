# 4.1 Generics and `generate`

## Generic descriptions (*les descriptions génériques*)

### The problem

You wrote an 8-bit counter. Now you need a 4-bit one and a 6-bit one. Copying the code three times and changing the numbers is error-prone.

### The solution: `generic`

The **`generic`** statement declares a **parameter** of the entity. Each time the component is **instantiated**, the parameter can get a **different value**.

```vhdl
-- 8-bit counter (fixed)                       -- generic counter
entity COUNTER8BIT is                          entity generic_COUNTER is
   port ( CLK, RST : in Std_logic;                generic(N : integer:=8);   -- default = 8
   Q : out Std_logic_vector( 7 downto 0));        port ( CLK, RST : in Std_logic;
end entity;                                       Q : out Std_logic_vector(N-1 downto 0));
                                               end entity;
```

The full generic version:

```vhdl
library ieee;
use ieee.std_logic_1164.all;
use IEEE.NUMERIC_STD.all;

entity generic_COUNTER is
   generic(N : integer:=8);
   port ( CLK, RST : in Std_logic;
          Q : out Std_logic_vector(N-1 downto 0));
end entity;

architecture RTL of generic_COUNTER is
   signal CNT: unsigned(N-1 downto 0);
begin
   process (CLK,RST)
   begin
      if RST = '1' then
         CNT <= (others => '0');      -- not "00000000": that only works for N = 8
      elsif rising_edge(CLK) then
         CNT <= CNT + 1;
      end if;
   end process;

   Q <= std_logic_vector(CNT);
end architecture;
```

> [!TIP]
> Notice `(others => '0')` instead of `"00000000"`. **Everything that depends on the size must be written with N** (or with `'range`, `'length`, `others`), otherwise the generic is useless.

### Instantiating a generic component

```vhdl
entity counters is
   port ( CLK, RST : in Std_logic;
          Count4: out std_logic_vector(3 downto 0); Count6: out std_logic_vector(5 downto 0));
end entity;

architecture arch of counters is
begin
   -- association by position
   U1: entity work.generic_COUNTER generic map(4)
       port map(CLK , RST, Count4);

   -- association by name
   U2: entity work.generic_COUNTER generic map (N => 6)
       port map (CLK => CLK, RST => RST, Q => Count6);
end architecture;
```

- `generic map (...)` comes **before** `port map (...)`, and there is **no semicolon between them**.
- Like `port map`, it accepts association **by position** or **by name**.
- If you omit `generic map`, the **default value** (`:= 8`) is used.

```mermaid
flowchart LR
    G["generic_COUNTER<br/>(one description)"] -- "generic map (4)" --> U1["U1: 4-bit counter"]
    G -- "generic map (N => 6)" --> U2["U2: 6-bit counter"]
    G -- "(no generic map)" --> U3["8-bit counter (default)"]
    style G fill:#d7e8f7,color:#000,stroke:#2457a6
```

---

## The `generate` statement (*l'instruction generate*)

`generate` lets you **create hardware in a loop or under a condition**, outside of a process. There are two forms:

**1) Regular structure** (*la structure régulière*): N copies

```vhdl
G1: for I in SOME_RANGE generate
   -- component instantiation or process
end generate;
```

**2) Optional structure** (*la structure optionnelle*): only if a condition holds

```vhdl
G2: if CONDITION generate
   -- component instantiation or process
end generate;
```

> [!IMPORTANT]
> **A `generate` label is mandatory** (`G1:`, `bascules:`…). The condition and range must be **known at compile time**: constants, generics, or the loop index. `generate` builds the **structure** of the circuit; it is not executed at run time.

> [!NOTE]
> **`for … generate` vs `for … loop`**:
>
> - `for … loop` is a **sequential** statement **inside a process**.
> - `for … generate` is a **concurrent** statement **outside processes**. It can replicate **component instances** and whole **processes**.

### Example: 4-bit register

The building block is a D flip-flop with an asynchronous reset:

```vhdl
entity bascule3 is
   port(clk, reset, D : in std_logic;
        Q : out std_logic);
end entity;
```

Four copies, one per bit:

```vhdl
library ieee;
use ieee.std_logic_1164.all;

entity registre is
   port( reset, clk : in std_logic;
         D_in : in std_logic_vector (1 to 4);
         D_out : out std_logic_vector(1 to 4));
end entity;

architecture RTL of registre is
   signal Q : std_logic_vector (1 to 4);
begin
   bascules: for i in 1 to 4 generate
      b: entity work.bascule3 port map(clk=>clk, reset=>reset,
                                       D=>D_in(i), Q=>D_out(i));
   end generate bascules;
End architecture;
```

![4-bit register with generate](../assets/ch4/generate-register.svg)

Quartus names each copy after the loop: `bascules:1:b`, `bascules:2:b`, and so on.

### Example: shift register with `for` + `if generate`

In a shift register, **the first and last stages are wired differently** from the middle ones:

| Stage | D input | Q output |
|---|---|---|
| first (i = 1) | `serial_in` | `Q(1)` |
| middle (1 < i < N) | `Q(i-1)` | `Q(i)` |
| last (i = N) | `Q(i-1)` | `serial_out` |

`if generate` handles each case:

```vhdl
library ieee;
use ieee.std_logic_1164.all;

-- Registre à décalage
entity registre_decalage_generate is
   generic (N_etages: integer:=4);
   port( serial_in, reset, clk : in std_logic;
         serial_out : out std_logic);
end entity;

architecture RTL of registre_decalage_generate is
   signal Q : std_logic_vector (1 to N_etages);
begin
   bascules: for i in 1 to N_etages generate

      test1: if i=1 generate
         b1: entity work.bascule3 port map(clk=>clk, reset=>reset, D=>serial_in, Q=>Q(1));
      end generate test1;

      test2: if i>1 and i<N_etages generate
         b2: entity work.bascule3 port map(clk=>clk, reset=>reset, D=>Q(i-1), Q=>Q(i));
      end generate test2;

      test3: if i=N_etages generate
         b3: entity work.bascule3 port map(clk=>clk, reset=>reset, D=>Q(i-1), Q=>serial_out);
      end generate test3;

   end generate bascules;
End architecture;
```

![Shift register](../assets/ch2/shift-register.svg)

Combined with the generic `N_etages`, **one description gives a shift register of any length**: `generic map (N_etages => 16)` builds a 16-stage one.

▶ Runnable: `code/ch4/01-generics-generate/` checks that the 4-bit counter wraps around while the 6-bit one doesn't, and that a pulse goes through the 4-stage and the 6-stage shift registers in 4 and 6 cycles.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Where is the generic declared, and where is its value chosen?</b></summary>

It is declared in the **entity** (`generic (N : integer := 8);`). Its value is chosen at **instantiation** (`generic map (N => 6)`), or the default value is used.

</details>

<details markdown>
<summary><b>2. Can a <code>for … generate</code> be written inside a process?</b></summary>

No. `generate` is a concurrent statement. Inside a process, use `for … loop`.

</details>

<details markdown>
<summary><b>3. With N_etages = 4, how many instances does each <code>if generate</code> create?</b></summary>

test1: 1 (i = 1); test2: 2 (i = 2, 3); test3: 1 (i = 4). Total 4 flip-flops.

</details>
