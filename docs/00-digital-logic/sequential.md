# 0.4 Sequential logic: flip-flops

*Logique séquentielle, les bascules*

## Combinational vs sequential

In a combinational circuit, no gate output is ever fed back to an input. As soon as an output **is fed back** (*rebouclée*) to an input, the state of the circuit depends on:

- the value of the inputs **now**,
- the value of the outputs **before**.

The circuit is still fully deterministic, but its state depends on the **whole sequence** of past inputs. That is **sequential logic** (*logique séquentielle*): time plays a role.

## Flip-flops (*bascules*)

Flip-flops are the **basic elements of sequential logic**, just as gates are for combinational logic. A flip-flop has:

- **two stable output states**, in which it can stay forever without outside action,
- **control inputs** to move from one state to the other.

---

## 1) The RS latch (*bascule RS*)

Two NOR gates, each output fed back to the other gate:

![RS latch](../assets/ch0/rs-latch.svg)

| S | R | Q | $\overline{Q}$ | Mode |
|:-:|:-:|:-:|:-:|---|
| 0 | 0 | $Q_0$ | $\overline{Q_0}$ | **MEMORY** (*mémoire*): keeps the previous state |
| 0 | 1 | 0 | 1 | **RESET** (*remise à 0*) |
| 1 | 0 | 1 | 0 | **SET** (*mise à 1*) |
| 1 | 1 | 0 | 0 | **"forbidden"** (*interdit*): Q and $\overline{Q}$ are no longer complementary |

($Q_0$ = the value of Q just before S = R = 0.)

![RS latch waveform](../assets/ch0/rs-latch-wave.svg)

- t1: S goes to 1, so SET: Q = 1.
- t2: S goes back to 0. Q **stays at 1**: the latch has **remembered** that S was 1.
- t3: R goes to 1, so RESET: Q = 0.
- t4: R goes back to 0. Q stays at 0.

**Characteristic equation** (from the Karnaugh map of Q as a function of S, R, Q0):

$$Q = S\cdot\overline{R} + Q_0\cdot\overline{R} = \overline{R}\cdot(Q_0 + S)$$

**Drawbacks**:

1. **Poor noise immunity**: any change of the inputs, even unwanted, can change the outputs.
2. **Hard to connect many latches together**: each one switches at its own pace, so they can't be synchronised.

## 2) The RS latch with enable (*bascule RS avec validation*, RS latch)

Two AND gates in front of the RS latch, controlled by an **enable** E: $S' = E\cdot S$, $R' = E\cdot R$.

- **E = 0**: S' = R' = 0, so the latch is in **memory mode** whatever R and S do.
- **E = 1**: it behaves like a normal RS latch.

## 3) The D latch (*bascule D*)

An RS latch with enable, plus an **inverter**: $S' = E\cdot D$, $R' = E\cdot\overline{D}$. Since R' and S' are always opposite when E = 1, the latch is never in memory mode then.

| E | Behaviour |
|:-:|---|
| 1 | **Q copies D** (transparent) |
| 0 | **Q holds** the value it had when E went to 0 |

Characteristic equation: $Q = D$ when E = 1. This is the **latch** of chapter 2. In VHDL it's what an **incomplete `if`** produces.

---

## Synchronous vs asynchronous circuits

| | **Asynchronous** | **Synchronous** |
|---|---|---|
| Sensitive to | input **levels** (0 / 1) | a **clock** input (CLK) sensitive to **edges** (*fronts*). The other inputs are read as levels |
| When does the state change? | whenever the inputs change, at uncontrolled times | **only at the clock edge**, whatever the inputs |
| Examples | all the latches above | flip-flops, counters, processors… |

Synchronous circuits are everywhere (computers, FPGAs): operations must happen **in a precise order**, paced by a **common clock**. They are also **less sensitive to noise**, because only the input values **at the clock edge** matter.

## 4) The master-slave structure (*structure maître-esclave*)

How do we make a circuit that samples D **only at an edge**? Use **two latches with complementary enables**:

![Master-slave](../assets/ch0/master-slave.svg)

| CLK | Master (input) | Slave (output) |
|:-:|---|---|
| 1 | **open**: copies D | **frozen**: Q doesn't move |
| 0 | **frozen**: keeps D from the moment CLK fell | **open**: copies the master |

Result: Q takes the value D had **at the falling edge of CLK**, and nothing else. Any change of D between two edges has **no effect** on Q. This is the **synchronous D flip-flop** (falling-edge version; swapping the enables gives a rising-edge one).

▶ Runnable: `code/ch0/03-sequential/` builds the RS latch from two NOR gates, the D latch from it, and the master-slave flip-flop from two D latches. The testbench checks that Q only changes at the falling edge.

---

## The synchronous flip-flops

On symbols, a **triangle** on the clock input means "edge-triggered", and a **bubble** in front of it means "falling edge".

![D flip-flop waveform](../assets/ch2/ff-waveform.svg)

Truth tables use $Q_n$ (just **before** the n-th active edge) and $Q_{n+1}$ (just **after**). The **excitation table** (*table des commandes*) answers the reverse question: *which inputs do I need for a given transition?* It is the table you use to design counters.

### D flip-flop (*bascule D*)

| $D_n$ | $Q_{n+1}$ |
|:-:|:-:|
| 0 | 0 |
| 1 | 1 |

| $Q_n \to Q_{n+1}$ | $D_n$ |
|:-:|:-:|
| 0 → 0 | 0 |
| 0 → 1 | 1 |
| 1 → 0 | 0 |
| 1 → 1 | 1 |

$$Q_{n+1} = D_n$$

### RS flip-flop

| $S_n$ | $R_n$ | $Q_{n+1}$ | |
|:-:|:-:|:-:|---|
| 0 | 0 | $Q_n$ | memory |
| 0 | 1 | 0 | reset |
| 1 | 0 | 1 | set |
| 1 | 1 | — | "forbidden" |

| $Q_n \to Q_{n+1}$ | $S_n$ | $R_n$ |
|:-:|:-:|:-:|
| 0 → 0 | 0 | Φ |
| 0 → 1 | 1 | 0 |
| 1 → 0 | 0 | 1 |
| 1 → 1 | Φ | 0 |

$$Q_{n+1} = S_n\cdot\overline{R_n} + \overline{R_n}\cdot Q_n$$

### JK flip-flop (*bascule JK*)

Like RS (J plays S, K plays R), but **J = K = 1 is allowed**: the output **toggles** (*bascule*, mode toggle).

| $J_n$ | $K_n$ | $Q_{n+1}$ | |
|:-:|:-:|:-:|---|
| 0 | 0 | $Q_n$ | memory |
| 0 | 1 | 0 | reset |
| 1 | 0 | 1 | set |
| 1 | 1 | $\overline{Q_n}$ | **toggle** |

| $Q_n \to Q_{n+1}$ | $J_n$ | $K_n$ |
|:-:|:-:|:-:|
| 0 → 0 | 0 | Φ |
| 0 → 1 | 1 | Φ |
| 1 → 0 | Φ | 1 |
| 1 → 1 | Φ | 0 |

$$Q_{n+1} = J_n\cdot\overline{Q_n} + \overline{K_n}\cdot Q_n$$

### The T flip-flop (*bascule T*)

A flip-flop that **toggles at every clock edge**. Two ways to make one:

- a JK with **J = K = 1**,
- a D whose $\overline{Q}$ is **fed back to D**.

It is the building block of **counters** (next page).

### Asynchronous inputs: PR and CLR

Real flip-flops also have **PR** (*preset*, forces Q = 1) and **CLR** (*clear*, forces Q = 0). They have **priority** over all other inputs. Depending on the chip they act **immediately** (asynchronous) or at the next edge (synchronous). When active low they are written $\overline{PR}$, $\overline{CLR}$.

> [!TIP]
> This is exactly the **asynchronous vs synchronous reset** of chapter 2. The FPGA flip-flops of the Cyclone V have a dedicated asynchronous clear input (**CLRN**), which is why asynchronous resets are cheaper there (chapter 4).

> [!NOTE]
> Datasheets also give **dynamic parameters**: maximum frequency, propagation and switching times, **setup and hold times**. They matter as soon as several flip-flops work together (see Fmax in [4.3](../04-advanced/sync-design-rules.md#rule-7-keep-combinational-paths-short)).

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Difference between a latch and a flip-flop?</b></summary>

A **latch** is level-sensitive: transparent while its enable is active. A **flip-flop** is edge-triggered: it samples its input only at the clock edge (master-slave structure).

</details>

<details markdown>
<summary><b>2. A JK flip-flop has J = K = 1 and Q = 0. What are Q after 1, 2 and 3 clock edges?</b></summary>

1, 0, 1. It toggles at every edge.

</details>

<details markdown>
<summary><b>3. Using the excitation table, which D input gives the transition 1 → 0?</b></summary>

D = 0. For a D flip-flop, D is simply the next value.

</details>
