# Quartus Prime: from VHDL to the board

*Guide d'utilisation de Quartus Prime*

## 1. Create a project

FPGA tools work with **projects**: a project defines the environment (target FPGA, tools, constraints…) and lets several developers put their work together.

> [!WARNING]
> Quartus **doesn't create a folder** for the project: it writes many files and folders (`db/`, `output_files/`, `.qsf`, `.qpf`…) **in the folder you give it**. Always give a **new, dedicated folder**, otherwise these files end up scattered on your desktop.

1. *File ▸ New Project Wizard* (or the **New Project Wizard** button), *Next*.
2. **Directory, Name, Top-Level Entity**:
    - working directory: a new folder, for example `C:/Users/<you>/FPGA/counter` (it is created if it doesn't exist);
    - project name, for example `counter`;
    - top-level entity: the name of the **entity** at the top of the hierarchy. It is **case sensitive** and must match exactly the name in the VHDL file.
3. *Next*, choose **Empty project**, *Next*.
4. **Add Files**: you can skip it (files are added later), *Next*.
5. **Family, Device & Board Settings**: family **Cyclone V (E/GX/GT/SX/SE/ST)**; paste **`5CSEMA5F31C6`** in the *Name filter* field, then select that device in the list (32 070 ALMs, 457 I/Os).
6. *Finish*.

## 2. Add the VHDL files

1. Open the **Project Navigator** (*View ▸ Utility Windows ▸ Project Navigator*) and choose the **Files** view in its drop-down list.
2. Right-click **Files** ▸ **Add/Remove Files in Project…**, browse, add your `.vhd` files.
3. Right-click the top-level file ▸ **Set as Top-Level Entity**.

> [!NOTE]
> The **top-level entity** is the component that contains all the others: its ports become the pins of the FPGA. When the project has several files, Quartus must know which one is the top. The testbench is **not** added to the Quartus project: it isn't synthesizable.

## 3. Compile the design

The **Tasks** window (*View ▸ Utility Windows ▸ Tasks*) shows the whole flow:

| Step | What it does |
|---|---|
| **Analysis & Synthesis** | checks the VHDL and translates it into logic (LUTs, flip-flops…) |
| ↳ *Analysis & Elaboration* | only the first part: checks the code and builds the **RTL** view (fast) |
| **Fitter (Place & Route)** | chooses **where** each element goes in the chip and how to connect them |
| **Assembler** | generates the programming file **`.sof`** |
| **Timing Analysis** | computes the delays and checks the clock constraints |
| **EDA Netlist Writer** | files for other tools (not used here) |
| **Program Device** | opens the Programmer to load the `.sof` into the board |

Double-click **Compile Design** (or the ▶ button of the toolbar, or *Processing ▸ Start Compilation*) to run all the steps. Quartus writes a **report** for each step; if everything is correct the console says there is no error.

> [!TIP]
> To only **check the code** or look at the RTL, run just **Analysis & Elaboration**: it takes a few seconds instead of minutes.

## 4. Look at the result: the Netlist Viewers

*Tools ▸ Netlist Viewers*:

| Viewer | Shows | Needs at least |
|---|---|---|
| **RTL Viewer** | your design translated to **RTL** (registers, muxes, adders, gates): the first graphical check, before simulation | Analysis & Elaboration |
| **State Machine Viewer** | the **state diagram** of each FSM it recognized | Analysis & Elaboration |
| **Technology Map Viewer (Post-Mapping)** | the circuit after synthesis, in the FPGA's real resources (LUTs, flip-flops) | Analysis & Synthesis |
| **Technology Map Viewer (Post-Fitting)** | the circuit after placement and routing | Fitter |

> [!WARNING]
> If you change the code without rerunning the step, the viewer shows **the old design**.

The RTL Viewer is the best way to check what your VHDL becomes: a latch where you expected logic, a flip-flop too many… (all the "what hardware is produced" sections of chapters 2–4).

## 5. Assign the pins

1. Run a first compilation (at least Analysis & Synthesis) so that Quartus knows your ports.
2. *Assignments ▸ Pin Planner*: in the **Location** column, give each port its pin number, taken from the board's pin table ([5.1](../05-de1soc/board.md#from-vhdl-ports-to-physical-pins)).
3. **Compile again**: the pins are only taken into account by a new compilation.

Faster: copy the lines of `code/ch5/de1soc_pins.tcl` into the project's `.qsf` file (or *Tools ▸ Tcl Scripts*), with ports named like the board (`CLOCK_50`, `KEY`, `SW`, `LEDR`, `HEX0`…).

## 6. Add the clock constraint (`.sdc`)

The timing analyzer **doesn't know the frequency** of the external clock. You give it in an **SDC** file (*Synopsys Design Constraints*).

**With the GUI:**

1. In *Tasks*, under Timing Analysis, double-click **Timing Analyzer**.
2. In its *Tasks* window, double-click **Read SDC File** (the design loads with its pins).
3. *Constraints ▸ Create Clock*: name `CLOCK_50`, **period 20 ns**, rising at 0 ns, falling at 10 ns.
4. *Targets* ▸ `…` ▸ **List**, select `CLOCK_50`, move it to the right with the arrow, OK, then **Run**.
5. *Constraints ▸ Write SDC File*, give a name (for example `TimingConstraints.sdc`), OK. Close the Timing Analyzer.
6. Back in Quartus: under Timing Analysis, **Edit Settings** ▸ category *Timing Analyzer* ▸ *File name* `…` ▸ select your `.sdc` file, **Add**, OK.
7. **Compile again.**

**Or by hand**: create a text file `de1soc.sdc` with these lines, and add it the same way (step 6):

```tcl
create_clock -name CLOCK_50 -period 20.000 [get_ports CLOCK_50]
derive_clock_uncertainty
```

## 7. Check the timing

In the compilation report: **Timing Analyzer ▸ Slow 1100mV 85C Model** (the slowest case: hot chip, lowest voltage).

| Report | Must show | Meaning |
|---|---|---|
| **Timing Closure Recommendations** | **no failing paths** | every path meets its constraints |
| **Setup Summary** | **positive slack** | data arrive **early enough** before the next edge: $Slack_{setup} = T_{clk} - (t_{co} + t_{su} + t_{pd})$ |
| **Hold Summary** | **positive slack** | data don't arrive **too early**: they stay stable long enough after the edge, $Slack_{hold} = t_{co} + t_{pd} - t_h$ |
| **Fmax Summary** | **Fmax > 50 MHz** | estimated maximum frequency of the paths analysed (to be confirmed by setup and hold) |

The symbols are those of [4.3, rule 7](../04-advanced/sync-design-rules.md#rule-7-keep-combinational-paths-short).

Example, the `uart_echo` design of chapter 5: setup slack **+15.9 ns**, hold slack **+0.30 ns**, Fmax **246 MHz** ✅.

**If there are failing paths:**

- **Setup violation**: too much combinational logic between two flip-flops (a division, for example, creates a large combinational block). Shorten the logic in the VHDL, insert **intermediate registers** (*pipeline*), or use a lower clock frequency if the project allows it.
- **Hold violation**: the minimum delay of the path is too short. Quartus usually fixes it itself during placement and routing.

## 8. Program the board

1. Connect the **USB-Blaster** port of the DE1-SoC to a USB port of the PC.
2. Power the board and press the **ON/OFF** button (the factory demo lights the LEDs and displays).
3. *Tasks* ▸ double-click **Program Device (Open Programmer)**.
4. The programmer **USB-Blaster** (`DE-SoC [USB-1]`) is normally detected. Otherwise: **Hardware Setup**, double-click `DE-SoC [USB-1]`, Close.
5. Click **Auto Detect**, choose **5CSEMA5**, OK. **Two devices** appear in the JTAG chain: `SOCVHPS` (the processor) and `5CSEMA5` (the FPGA).
6. Right-click the **5CSEMA5** line ▸ **Change File**, open `output_files/<project>.sof`.
7. Tick **Program/Configure** on that line and click **Start**. The progress bar must show **100% (Successful)**.

> [!NOTE]
> The configuration is stored in the FPGA's **SRAM** cells: it is **lost when the board is switched off** (chapter 1). Program it again after each power-up.

### The USB-Blaster driver (Windows)

If the board appears as an **unknown device** in the Device Manager, the driver is missing. It is in the Quartus folder, but on some Windows versions it can only be installed after **disabling driver signature enforcement**:

1. Save your work, then *Settings ▸ Recovery ▸ Advanced startup ▸ Restart now* ▸ *Troubleshoot ▸ Advanced options ▸ Startup Settings ▸ Restart* ▸ **Disable driver signature enforcement**.
2. In the **Device Manager**, right-click the unknown device ▸ *Update driver* ▸ *Browse my computer* ▸ folder **`C:\intelFPGA_lite\20.1\quartus\drivers`**.

---

## Everything from the command line

The same flow without the GUI, with the files of `code/ch5/` (`create_project.tcl`, `de1soc_pins.tcl`, `de1soc.sdc`) copied next to the VHDL files:

```text
set Q=C:\intelFPGA_lite\20.1\quartus\bin64

%Q%\quartus_sh -t create_project.tcl uart_echo uart_echo seg7.vhd uart_tx.vhd uart_rx.vhd uart_echo.vhd
%Q%\quartus_sh --flow compile uart_echo
%Q%\quartus_pgm -m jtag -o "p;output_files/uart_echo.sof@2"
```

1. `create_project.tcl` creates the project (device, top level, files, pins, `.sdc`).
2. `--flow compile` runs synthesis, fitter, assembler and timing analysis. Results: `output_files/uart_echo.fit.summary` (resources), `output_files/uart_echo.sta.summary` (slacks).
3. `quartus_pgm` programs the `.sof` into **device 2** of the JTAG chain, the FPGA (device 1 is the HPS).

Steps 1 and 2 were run on the examples of chapter 5; step 3 needs the board connected.

---

## ✅ Check yourself

<details markdown>
<summary><b>1. You changed the pins in the Pin Planner but the board behaves as before. Why?</b></summary>

Pin assignments are only applied by a **new compilation**. Recompile and program the new `.sof`.

</details>

<details markdown>
<summary><b>2. The Setup Summary shows a slack of −3.2 ns at 50 MHz. What does it mean, and what can you do?</b></summary>

A path is 3.2 ns too slow: data arrive after the setup window of the next edge (the circuit only works up to about 1 / (20 + 3.2 ns) ≈ 43 MHz). Shorten the combinational logic, add pipeline registers, or lower the clock frequency.

</details>

<details markdown>
<summary><b>3. Why isn't the testbench added to the Quartus project?</b></summary>

It is **not synthesizable** (`wait for`, `after`, no ports…). It is only for simulation, in ModelSim.

</details>
