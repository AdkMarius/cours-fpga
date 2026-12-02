# 1. Introduction to FPGAs and VHDL

> Goal of this page: understand **what an FPGA is**, **why we use one**, **how it is built inside**, and **how we go from VHDL code to a working circuit**.

---

## 1.1 Software vs hardware implementation

An **algorithm** (a recipe to compute something) can be run in two very different ways:

| | **Software implementation** (*implémentation logicielle*) | **Hardware implementation** (*implémentation matérielle*) |
|---|---|---|
| Who runs it? | A **processor** (CPU) that reads instructions one after another | **Logic gates** (and/or analog components) wired together to do *exactly* this computation |
| How? | Same general-purpose circuit, different program | A circuit built **for** this algorithm |
| Parallelism | Limited by the number of cores | Many operations really happen **at the same time**, each with its own hardware |

### Worked example: $S = A x^2 + B y + C$

**In software**, a CPU has one ALU (*Arithmetic Logic Unit*) and some registers. It must do one operation per step:

```text
t1 <- x
t2 <- y
t3 <- A * t1      -- A·x
t3 <- t3 * t1     -- A·x²
t2 <- B * t2      -- B·y
t3 <- t2 + t3     -- A·x² + B·y
S  <- t3 + C
```
→ **7 cycles**, because everything goes through the same ALU.

**In hardware**, we simply build one multiplier/adder per operation and wire them together. Operations that do not depend on each other run **in parallel**:

```mermaid
flowchart LR
    A[A] --> M1((×))
    x[x] --> M1
    x --> M2((×))
    M1 -- "A·x" --> M2
    B[B] --> M3((×))
    y[y] --> M3
    M2 -- "A·x²" --> ADD1((+))
    M3 -- "B·y" --> ADD1
    ADD1 --> ADD2((+))
    C[C] --> ADD2
    ADD2 --> S[S]
```

- Cycle 1: `A·x` **and** `B·y` are computed at the same time.
- Cycle 2: `A·x · x` (= A·x²).
- Cycle 3: the additions.

→ **3 cycles** instead of 7.

> [!NOTE]
> **Where do CPUs, GPUs and FPGAs stand?**
>
> - **CPU**: parallelism limited by the number of cores and the architecture.
> - **GPU**: very high parallelism, ideal for the *same* operation repeated on huge amounts of data, but you don't control the hardware itself.
> - **FPGA**: you design a specialised circuit where **many different processing tasks run in parallel**, with **precise control of the hardware**. Depending on the circuit and the available resources, dozens or even hundreds of hardware operations can run simultaneously.

### Why not always use hardware? (*Contraintes et critères de choix*)

| Constraint | Why hardware is harder |
|---|---|
| **Design complexity** | Needs specific skills and a more complex verification phase |
| **Time-to-market** | Design + verification + validation steps make development longer |
| **Cost** | Depends on development time, tools, hardware resources and production volume |

👉 The choice between hardware and software depends on the product's constraints: **performance, power consumption, real-time constraints (latency, meeting deadlines), development time, cost and flexibility**.

---

## 1.2 Integrated circuits and where FPGAs fit

- A **standard integrated circuit** (*circuit intégré standard*) has one fixed function: a multiplexer, an encoder, a memory, a microprocessor…
- An **ASIC** (*Application-Specific Integrated Circuit*) groups many functions on one chip to implement **one specific application**. It can be optimised for:
    - high computing performance,
    - low power consumption,
    - small silicon area.

ASICs come in two big families, **full custom** and **semi-custom**. FPGAs are part of the semi-custom family, in the **configurable circuits (PLD)** branch:

```mermaid
flowchart TD
    ASIC --> CUSTOM["CUSTOM"]
    ASIC --> SEMI["SEMI-CUSTOM"]
    CUSTOM --> SM["Full-custom circuits<br/>(circuits sur mesure)"]
    CUSTOM --> PC["Standard-cell circuits<br/>(circuits précaractérisés)"]
    SEMI --> PD["Gate arrays<br/>(circuits prédiffusés)"]
    SEMI --> CF["Configurable circuits = PLD<br/>(circuits configurables)"]
    SM --> FC[Full Custom]
    PC --> SC[Standard cell]
    PD --> SOG[Sea of gates]
    PD --> GA[Gate array]
    CF --> FPGA
    CF --> CPLD
    CF --> SPLD
    FPGA --> SRAM
    FPGA --> AF[Antifuse]
    SPLD --> PAL
    SPLD --> GAL
    SPLD --> PLA
    style CF fill:#ffd8a8,color:#000,stroke:#e8590c
    style FPGA fill:#ffd8a8,color:#000,stroke:#e8590c
    style CPLD fill:#ffd8a8,color:#000,stroke:#e8590c
    style SPLD fill:#ffd8a8,color:#000,stroke:#e8590c
```

*Left = fixed circuits (ASIC). Right (orange) = configurable circuits (PLD).*

### The four kinds of ASIC/PLD design

| Type | French term | Who decides what? | Pros / cons |
|---|---|---|---|
| **Full-custom** | *circuits sur mesure* | Every logic cell and component is designed for the application; each **transistor** and its connections can be optimised | ➕ maximum freedom (performance, power, area) · ➖ very **long and expensive** design |
| **Standard-cell** | *circuits précaractérisés* | Designer uses a **library of pre-designed cells** (AND, OR, NAND, flip-flops, multiplexers…; inside a cell the transistors are fixed), picks and assembles them; the **routing between cells** is custom | ➕ faster to design than full-custom |
| **Gate array** | *circuits prédiffusés* | Transistors are already placed in a **regular matrix** (positions fixed). Designer only defines the logic functions made from them and the routing. Two layouts: *channeled gate array* (rows with routing channels) and *sea-of-gates* (full matrix) | Lost most of its historical advantage (shorter fabrication). Today standard-cell gives a better trade-off |
| **PLD** (configurable) | *circuits configurables* | Physical architecture and positions of logic and wires are **fixed at fabrication**. The **user configures** some logic and some interconnections | ➕ change the system's behaviour **by programming/configuring it**, no new chip needed |

### The PLD family in detail

**SPLD — Simple PLD**

- **PAL** (*Programmable Array Logic*): a **programmable AND matrix** (usually programmable only once) followed by a **fixed OR matrix**. It implements **sums of products**. Example:

    $$
    f_1 = x_1 x_2 \overline{x_3} + \overline{x_1} x_2 x_3 \qquad
    f_2 = \overline{x_1}\,\overline{x_2} + x_1 x_2 x_3
    $$

    Each product term ($x_1 x_2 \overline{x_3}$, …) is one AND gate, whose inputs are chosen by programming. The OR gates that add up the products are fixed.

- **GAL** (*Generic Array Logic*): a **re-programmable PAL**.
- **PLA** (*Programmable Logic Array*): **both** the AND and the OR matrices are programmable. It may be re-programmable depending on the technology.

> [!TIP]
> **Reminder: sum of products**
>
> Any Boolean function can be written as an OR of ANDs. That's why a "programmable AND matrix + OR matrix" can implement any function, as long as there are enough gates.

**CPLD — Complex PLD**

Several programmable logic blocks (usually PAL-like) connected by a **global programmable interconnection matrix**. Can build more complex circuits than an SPLD.

```mermaid
flowchart LR
    IO1[I/O] <--> P1[PLD]
    IO2[I/O] <--> P2[PLD]
    P1 <--> M[Global interconnection matrix]
    P2 <--> M
    M <--> P3[PLD]
    M <--> P4[PLD]
    P3 <--> IO3[I/O]
    P4 <--> IO4[I/O]
```

**FPGA — Field Programmable Gate Array**

- A **matrix of configurable logic blocks**
- with **re-programmable connections** between them.

FPGAs are used for more complex functions than CPLDs because they contain **combinational and sequential resources** plus complex components (**memories, DSP blocks, processors**…).

---

## 1.3 What is an FPGA?

**FPGA = Field-Programmable Gate Array**

- **Field-programmable** (*programmable sur place*): the **user** can program it, and **re-program** it, after it has been manufactured, "in the field".
- **Gate array** (*matrice de cellules logiques*): it is a big grid of logic cells.

![FPGA fabric](assets/ch1/fpga-fabric.svg)

An FPGA chip is made of five kinds of resources:

1. **Logic blocks** (*blocs logiques*): do the computing.
2. **Memory blocks** (*blocs mémoires / blocs RAM*): store data.
3. **I/O blocks** (*blocs d'E/S*): connect to the outside world (pins).
4. **DSP blocks** (multipliers, *multiplicateurs*): fast arithmetic.
5. **Routing + switch boxes** (*boîtes de commutation*): the wires and the programmable switches that connect everything.

Modern FPGAs can also contain **processors**.

---

## 1.4 Inside an FPGA (*Structure d'un FPGA*)

### 1.4.1 Logic blocks: LUT + flip-flop + multiplexer

The key idea is the **LUT** (*LookUp Table*). A LUT is a tiny memory that stores the **truth table** of a function. The inputs are used as the **address**, and the stored bit at that address is the output.

So **any** combinational function of N inputs fits in one N-input LUT. You just fill in the table.

**Example from the course.** Take this combinational circuit (*logique combinatoire*):

![Combinational example](assets/ch1/combinational-example.svg)

Its equation is:

$$
Z = \overline{A}\cdot B + C\cdot D
$$

Its truth table (*table de vérité*):

| A | B | C | D | $\overline{A}B$ | $CD$ | **Z** |
|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| 0 | 0 | 0 | 0 | 0 | 0 | **0** |
| 0 | 0 | 0 | 1 | 0 | 0 | **0** |
| 0 | 0 | 1 | 0 | 0 | 0 | **0** |
| 0 | 0 | 1 | 1 | 0 | 1 | **1** |
| 0 | 1 | 0 | 0 | 1 | 0 | **1** |
| 0 | 1 | 0 | 1 | 1 | 0 | **1** |
| 0 | 1 | 1 | 0 | 1 | 0 | **1** |
| 0 | 1 | 1 | 1 | 1 | 1 | **1** |
| 1 | 0 | 0 | 0 | 0 | 0 | **0** |
| 1 | 0 | 0 | 1 | 0 | 0 | **0** |
| 1 | 0 | 1 | 0 | 0 | 0 | **0** |
| 1 | 0 | 1 | 1 | 0 | 1 | **1** |
| 1 | 1 | 0 | 0 | 0 | 0 | **0** |
| 1 | 1 | 0 | 1 | 0 | 0 | **0** |
| 1 | 1 | 1 | 0 | 0 | 0 | **0** |
| 1 | 1 | 1 | 1 | 0 | 1 | **1** |

The FPGA does **not** build the NOT/AND/OR gates. It stores the 16 bits of the **Z** column in a **4-input LUT**. When `ABCD = 0011`, the LUT reads address 3 and outputs `1`.

A logic element puts together:

![Logic element](assets/ch1/logic-element.svg)

- a **LUT** for the combinational part,
- a **flip-flop (FF)** (*bascule*) to **memorise** the result on a clock edge (sequential logic),
- a **multiplexer** that chooses whether the output is the **registered** value (FF) or the **direct** LUT value.

> [!NOTE]
> **On our board: Cyclone V → ALM**
>
> On the Cyclone V (Altera/Intel), the FPGA we use, logic blocks are called **ALMs** (*Adaptive Logic Modules*).
>
> - An ALM contains, among other things, **LUTs, flip-flops, multiplexers and carry logic** (*logique de retenue*, for fast adders).
> - In **normal mode**, the ALM's two LUTs can implement **two functions of up to 4 inputs each**, or **one function of up to 6 inputs**.
> - More complex functions use **several ALMs**.

### 1.4.2 Memory blocks (*blocs mémoires*)

Dedicated RAM blocks, configurable as **RAM or ROM**. They are often **dual-port**: two independent ports (A and B), each with its own data in, data out, address and clock (`DIA/DOA/ADDRA/CLKA`, `DIB/DOB/ADDRB/CLKB`).

### 1.4.3 I/O blocks (*blocs d'E/S*)

They support **many I/O electrical standards** (LVTTL, LVCMOS33, LVCMOS25, SSTL, HSTL, LVDS…), in two big categories:

![Single-ended vs differential](assets/ch1/single-vs-differential.svg)

| | **Single-ended** | **Differential** (*différentiel*) |
|---|---|---|
| Wires | 1 wire per signal | 2 wires per signal |
| What is measured | Voltage relative to a **common reference**, usually ground (GND) | The **difference of potential** between the 2 wires |
| Noise | Sensitive | **Better immunity** to electromagnetic noise, thanks to **common-mode rejection** (*rejet du bruit en mode commun*) |
| Examples | LVTTL (3.3 V), LVCMOS33 (3.3 V), LVCMOS18 (1.8 V), PCI, SSTL, HSTL | LVDS (2.5 V), RSDS |

### 1.4.4 DSP blocks (*Digital Signal Processing*)

**Dedicated hardware optimised for arithmetic**: multipliers, adders, accumulators. They efficiently implement **MAC** operations (*multiply-accumulate*: `acc ← acc + a·b`), which are used everywhere in signal processing (filters, FFT…).

### 1.4.5 Processors inside FPGAs

```mermaid
flowchart LR
    S["<b>Soft-core</b><br/>(older FPGAs)<br/>CPU built out of logic<br/>blocks + memories"] --> H["<b>Hard-core</b><br/>CPU etched directly on<br/>the FPGA die<br/>(faster, lower power)"]
    H --> SOC["<b>SoC FPGA</b><br/>(modern)<br/>full processor system:<br/>dual-core CPU, memory<br/>controllers, serial, network…<br/>+ programmable logic"]
```

Our **DE1-SoC** board uses a **Cyclone V SoC**: an ARM processor system (called HPS) + FPGA fabric on the same chip.

---

## 1.5 How an FPGA is configured (*Configuration d'un FPGA*)

- The configuration is stored in **memory cells spread across the chip**, usually next to the resource they configure. In most FPGAs these are **SRAM** cells. Some FPGAs use **Flash** or **Antifuse** instead.
- In SRAM-based FPGAs, the configuration bits:
    - define the **logic function of each LUT**,
    - configure the **interconnections** between logic resources,
    - set the **operating modes** of logic blocks, DSP blocks and memories,
    - set the **I/O parameters** (electrical standard, signal direction…).
- The design tools produce a **bitstream**: a binary file containing the whole configuration, plus some control/synchronisation info. It is loaded into the SRAM cells to configure the blocks and connections.
- ⚠️ **SRAM is volatile**: it forgets everything when power is off. An SRAM FPGA therefore often uses an **external non-volatile memory** to store its configuration and **reload it at every power-up**.

---

## 1.6 History and vendors

| Period | What FPGAs contained |
|---|---|
| **1990s** | Mostly programmable logic blocks + configurable interconnect, limited capacity. Systems needed many **external** chips (processors, memories, specialised circuits) |
| **2000s** | Bigger capacity, **embedded memory blocks** and **dedicated DSP** resources. They could take over functions that used to need specialised chips, but external processors/DSPs were sometimes still needed |
| **2010s → today** | Logic + memories + DSP + (in some families) **hard processors**. **SoC FPGAs** put a processor and programmable logic on the same chip: they can be the heart of a full electronic system (still often with external memories and interface chips) |

**Main FPGA vendors** (*principaux fabricants*):

- **AMD** (formerly Xilinx)
- **Altera** (formerly Intel FPGA; maker of our Cyclone V)
- Lattice Semiconductor
- Microchip
- QuickLogic

Example (Xilinx 7-series range): **Artix-7** (lowest power/cost) → **Kintex-7** → **Virtex-7** (highest performance), and **Zynq** (SoC with a dual ARM Cortex-A9). Prices go from ~100 € (Zynq Z-7020) to ~11 200 € (Virtex-7 690T). *FLOPS = Floating-Point Operations Per Second.*

---

## 1.7 FPGA vs other platforms

### ASIC vs FPGA

| | **ASIC** | **FPGA** |
|---|---|---|
| ➕ | High integration · Best performance (speed, area, power optimised) · **Low cost for large volumes** | **Fast prototyping and validation** · Shorter time-to-market · **Reconfigurable after fabrication** · Low initial cost · Can evolve without making a new chip |
| ➖ | **High initial costs** (design, verification, fabrication) · Longer development · Function fixed after fabrication · A hardware bug = a new chip version (expensive) · Needs a specialised foundry | Resources (logic, memory, routing) **limited by the chosen FPGA** · Performance and energy efficiency **lower than an ASIC** · **High unit cost for large series** |

### CPU vs MCU vs GPU vs FPGA

| Criterion | **CPU** | **MCU** (microcontroller) | **GPU** | **FPGA** |
|---|---|---|---|---|
| Use | Many diverse applications | Embedded control/command | Massively parallel, same op on lots of data (SIMT) | Specific apps needing parallel or real-time processing, strict timing, custom interfaces |
| Programming | Easy, rich ecosystem | Easy, rich ecosystem | Fairly easy, rich ecosystem | **More complex** |
| Hardware flexibility | Barely customisable | Barely customisable | Barely customisable | **Architecture tailored to the app** |
| Sequential computing | High performance | Depends on CPU | Possible, but shines with parallelism | Possible, but shines with parallelism |
| Parallel computing | Multiple cores + specialised units | Limited | Very good for massive data-parallel work | **High degree of hardware parallelism**, varied tasks |
| Latency / determinism | Variable (OS…) | Predictable possible | Can be high (CPU↔GPU transfers) | **Low latency, deterministic timing** |
| Peripheral interfaces | Needs external controllers | A limited number built in (SPI, I²C, UART) | Needs external controllers | **Implement your own controllers (SPI, I²C, UART…), several in parallel** |
| Resources | Large external memory | Varies | Many compute units, high memory bandwidth | Limited by the chosen FPGA |
| Power | Depends | Generally **low** | Can be high | Depends on the design (often higher than an MCU) |

### FPGA strengths (*points forts*)

- **Rapid prototyping**: test and change a hardware architecture without making an ASIC.
- **Low initial development cost**: good for prototypes and small series.
- **Adaptability**: update the hardware to follow new standards and protocols.
- **Hardware parallelism**: many independent processing units, within the available resources.
- **Customisation**: architectures tailored to the application, which is hard to get with CPU/MCU/GPU.
- **Varied tasks in parallel**: different tasks at the same time, not just the same operation on different data like a GPU.
- **Timing control**: low latency and predictable timing.

### Applications

Typical uses: systems handling several data streams at once, low-latency or strict-timing applications, signal processing, data acquisition, computer vision, custom interfaces.

- **Microsoft**:
    - Bing: speeding up search-result ranking.
    - Azure: speeding up network processing in data centres.
    - Brainwave: deep-learning inference.
- **Retro gaming**:
    - **MiSTer**: open source, started in 2017, based on the Terasic DE10-Nano board with a **Cyclone V**.
    - **Analogue Pocket**: recreates old consoles in hardware, which is more faithful (timing, latency) than software emulation.
- **Embedded systems**:
    - automotive (ADAS, radar/camera), robotics, medical imaging,
    - telecom (5G), military/aerospace, space, IoT (edge computing), video.
- **Digital circuit design and validation**: prototyping ASICs before fabrication, emulating complex circuits, verifying hardware architectures.
- **Enterprise computing**:
    - data processing (compression, filtering, sorting: offloads the CPUs and can use less power than GPUs),
    - finance (risk analysis, high-frequency trading),
    - AI **inference** (GPUs are preferred for *training*; FPGAs for low-latency, energy-efficient inference),
    - image/video processing (compression, filtering, real-time analysis, with stages in parallel or as a pipeline).

---

## 1.8 How do you program an FPGA? (*Comment programmer un FPGA ?*)

There are three main ways:

| # | Method | Idea | When |
|---|---|---|---|
| 1 | **Schematic** (*schématique*) | Draw gates and wires in the tool (e.g. a XOR between pins `PIN_N25`, `PIN_N26` → `PIN_AE23` in Quartus). The tool places them on the FPGA's gates, flip-flops, muxes and I/O | Small projects only |
| 2 | **HDL** (*Hardware Description Language*), e.g. **VHDL** | Write text describing the hardware. The tool **automatically translates it into flip-flops and logic gates**, then **maps** them onto the FPGA's resources | ✅ **This module** |
| 3 | **HLS** (*High-Level Synthesis*) | Write C/C++/SystemC → the tool generates HDL → then gates → FPGA | Another module next year |

```mermaid
flowchart LR
    C["C / C++ / SystemC"] -- "HLS tool" --> H["HDL (VHDL)"]
    H -- "synthesis" --> N["Gates + flip-flops<br/>(netlist)"]
    N -- "mapping, place & route" --> F["FPGA resources"]
```

> [!TIP]
> **Why learn HDL even if HLS exists?**
>
> Real FPGA projects often mix hand-written HDL blocks with HLS-generated blocks. Knowing hardware design principles helps you:
>
> - understand what the generated blocks do,
> - find bugs,
> - improve performance and resource usage.

---

## 1.9 The VHDL language

- **VHDL** = **VHSIC** Hardware Description Language
- **VHSIC** = *Very High Speed Integrated Circuit*
- VHDL describes the **structure** and the **behaviour** of a digital circuit.

> [!WARNING]
> **VHDL is not a programming language**
>
> You are not writing instructions for a processor to run one after another. You are **describing a circuit**. All the "lines" of your description exist **at the same time** as physical hardware.

As a **standardised** language, VHDL gives you:

- a common, **vendor-independent** description (the same code targets Altera, AMD…),
- easier documentation and maintenance,
- the ability to **simulate and verify** a circuit **before** it is built,
- easier reuse and evolution of hardware designs.

### History (*Évolution du langage VHDL*)

| Year | Event |
|---|---|
| 1981 | Launched by the **US DoD** (Department of Defense) to solve the "hardware life-cycle crisis" |
| 1983–85 | Base language developed by Intermetrics, IBM and TI |
| 1986 | All rights transferred to the **IEEE** |
| 1987 | First standard: **IEEE 1076-1987** |
| 1994 | Revised standard **VHDL-1076-1993** (all you need, used by ~90% of designers). The `-93` in `vcom -93` refers to this |
| 2002 | IEEE 1076-2002 |
| 2009 | **VHDL-2008** (IEEE 1076-2008), covered in Chapter 4 |

### Similar languages (*langages similaires*)

- **Verilog**:
    - early 1980s, **C-like syntax**,
    - historically very common in the US, especially for ASICs,
    - now used worldwide alongside VHDL.
- **SystemVerilog**: extension of Verilog with advanced design and **verification** features (IEEE 1800).
- In **Europe**, VHDL is especially common in FPGA design for aeronautics, space, defence and industry. Verilog/SystemVerilog dominate ASIC design and verification.

Companies in Île-de-France using VHDL and FPGAs:

- Airbus Defence & Space (Paris)
- Safran (Les Ulis)
- MBDA (Le Plessis-Robinson)
- Elsys Design (Cachan)
- CEA List (Palaiseau)
- Serma Ingénierie (Paris)

---

## 1.10 The design flow: from VHDL to the board

*Processus de conception d'un système à partir d'une description HDL*

```mermaid
flowchart TD
    A["<b>1. HDL description</b><br/>(RTL)"] --> B["<b>2. Synthesis</b><br/>(synthèse)"]
    B --> C["<b>3. Place & route</b><br/>(placement et routage)"]
    C --> D["<b>4. Board programming</b><br/>(programmation de la carte)"]
```

| Step | What happens |
|---|---|
| **HDL description: RTL** (*Register-Transfer Level*) | You describe the circuit's behaviour as **signals sent / data transferred between registers**, plus the **logic operations** done on those signals |
| **Synthesis** (*synthèse*) | The tool translates your description into a circuit using **the target FPGA's resources** (LUTs, FFs…) and **optimises** it |
| **Place & route** (*placement et routage*) | Each piece of the synthesized circuit is **placed** on a physical block of the FPGA and the **connections** between blocks are made. This can be **slow** for big designs |
| **Programming** | The resulting circuit (bitstream) is **loaded onto the FPGA** |

> [!WARNING]
> **Why simulation matters**
>
> This flow is **much slower than compiling software**. You must check that your VHDL works **as early as possible**, which is the job of **simulation**.

### The three kinds of simulation

```mermaid
flowchart TD
    H["HDL description"] --> S1["Simulation<br/>(pre-synthesis)"]
    S1 --> Q1{"Is the design<br/>correct?"}
    Q1 -- no --> H
    Q1 -- yes --> SY["Synthesis"]
    SY --> S2["Simulation<br/>(post-synthesis)"]
    S2 --> Q2{"Is the design<br/>correct?"}
    Q2 -- no --> H
    Q2 -- yes --> PR["Place & route"]
    PR --> S3["Simulation<br/>(post-place & route)"]
    S3 --> Q3{"Are timing<br/>constraints met?"}
    Q3 -- no --> H
    Q3 -- yes --> P["Board programming"]
    style S1 fill:#4a7fd4,color:#fff
    style Q1 fill:#4a7fd4,color:#fff
```

| Simulation | Input of the simulator | What it checks |
|---|---|---|
| **Pre-synthesis** (*présynthèse*) | Your VHDL, turned into a generic **RTL circuit** (not yet mapped to the FPGA's resources) | **Functionality**: does the design do what I want? |
| **Post-synthesis** | The **circuit produced by synthesis** | That synthesis kept the right behaviour |
| **Post-place & route** | The placed and routed circuit **with real propagation delays** (logic + wires) | Behaviour **with estimated timing**. Used together with **STA** (*Static Timing Analysis*) for special timing scenarios |

**RTL vs synthesized: an example**

```vhdl
with SEL select
  Y <= A when '0',
       B when others;
```

- **Inferred RTL circuit** (*circuit RTL inféré*): a clean 2-to-1 **multiplexer**.
- **Synthesized circuit** (*circuit synthétisé*): the same function implemented with the FPGA's primitives (gates with inverted inputs, i.e. in practice a LUT with inputs `DATAA`, `DATAB`, `DATAC` → `COMBOUT`).

Truth table of the mux:

| SEL | A | B | **Y** |
|:-:|:-:|:-:|:-:|
| 0 | 0 | x | **0** |
| 0 | 1 | x | **1** |
| 1 | x | 0 | **0** |
| 1 | x | 1 | **1** |

*(x = "don't care": the value doesn't matter.)*

$$
Y = \overline{SEL}\cdot A + SEL \cdot B
$$

▶ Runnable version in the repo: `code/ch1/mux2/` (`mux2.vhd`, `mux2_tb.vhd`, `simu.do`). Open ModelSim in that folder and type `do simu.do`.

> [!TIP]
> **Verification methods used in this module**
>
> - Mainly **pre-synthesis simulation** (ModelSim), to catch **functional** bugs early.
> - **Timing constraints** are checked after place & route with the **STA tool** (Quartus Timing Analyzer).

---

## 1.11 Modelling VHDL vs synthesis VHDL

*VHDL de modélisation et VHDL de synthèse*

```mermaid
flowchart LR
    subgraph ALL["Full VHDL language (modelling)"]
        subgraph SYN["Synthesizable subset"]
            s["signals, processes,<br/>if, case, when…"]
        end
        ns["wait for 10 ns<br/>after 5 ns<br/>file I/O, report…"]
    end
```

**Modelling VHDL** (*VHDL de modélisation*)

- VHDL is a general-purpose language that describes the **logic and timing behaviour** of a digital system.
- It can model and simulate a system using features that **don't correspond to real hardware**.
- Example: explicit delays (`wait for`, `after`) are used in **testbenches** to generate stimuli and check behaviour. They are **not synthesizable** and do not appear in the final circuit.

**Synthesis VHDL** (*VHDL de synthèse*)

- It is a **subset** of the full language.
- Synthesis needs a good understanding of the target hardware architecture and of the resources available in the technology.
- **How you write the VHDL influences the hardware** that the synthesis tool generates.
- So you must follow **coding rules and good practices** to get an efficient implementation.

---

## 1.12 What you will be able to do at the end of the module

- Master the basics of VHDL. The same principles apply to other HDLs such as Verilog.
- Translate a **specification** (*cahier des charges*) into a VHDL hardware description.
- Apply VHDL **coding rules and good practices for synthesis**.
- Run a **functional simulation** of a VHDL description and analyse the results.
- Understand and analyse **synthesis results** (resources used, estimated performance…).
- **Implement and test** a circuit on an FPGA board.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. Why does the hardware version of S = A·x² + B·y + C need fewer cycles than the software version?</b></summary>

Because each operation has its **own** hardware (multipliers, adders). Independent operations (`A·x` and `B·y`) run **in parallel**. The CPU must push everything through **one** ALU, one step at a time.

</details>

<details markdown>
<summary><b>2. What is a LUT, and how many bits does a 4-input LUT store?</b></summary>

A **LookUp Table**: a tiny memory holding the truth table of a function. The inputs form the address. A 4-input LUT has $2^4 = 16$ addresses, so it stores **16 bits**, which is enough for **any** 4-input Boolean function.

</details>

<details markdown>
<summary><b>3. What happens to an SRAM-based FPGA's configuration when you unplug the board?</b></summary>

It is **lost** (SRAM is volatile). The bitstream must be reloaded at power-up, usually from an **external non-volatile memory** (Flash).

</details>

<details markdown>
<summary><b>4. PAL vs PLA: which matrices are programmable?</b></summary>

- **PAL**: AND matrix programmable, OR matrix **fixed**.
- **PLA**: **both** AND and OR programmable.
- **GAL**: a re-programmable PAL.

</details>

<details markdown>
<summary><b>5. Give two FPGA advantages over an ASIC, and one disadvantage.</b></summary>

- **Advantages**: reconfigurable after fabrication, fast prototyping, low initial cost, shorter time-to-market.
- **Disadvantages**: lower performance/energy efficiency, limited resources, high unit cost in large volumes.

</details>

<details markdown>
<summary><b>6. Is `wait for 10 ns;` synthesizable? Where is it used?</b></summary>

**No.** It belongs to *modelling VHDL*. It's used in **testbenches** to create stimuli over time.

</details>

<details markdown>
<summary><b>7. Which simulation takes real propagation delays into account?</b></summary>

The **post-place & route** simulation, used together with static timing analysis (**STA**).

</details>
