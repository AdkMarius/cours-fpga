# Tools: ModelSim and Quartus Prime

*Les outils*

Two programs from Intel are used in this module:

| Tool | Role | Works on |
|---|---|---|
| **ModelSim** (Intel FPGA Starter Edition) | **simulation**: checks that the VHDL behaves as expected, with waveforms | your PC only |
| **Quartus Prime Lite 20.1** | **synthesis**, placement and routing, timing analysis, **programming** the board | your PC + the DE1-SoC |

The recommended order of work (see the design flow in [1.10](../01-fpga-intro.md#110-the-design-flow-from-vhdl-to-the-board)):

```mermaid
flowchart TD
    A["1. Write the VHDL<br/>(any text editor)"] --> B["2. Simulate in ModelSim<br/>testbench + simu.do"]
    B -- "wrong behaviour" --> A
    B -- "OK" --> C["3. Quartus: create the project,<br/>add the files, set the top level"]
    C --> D["4. Analysis & Elaboration<br/>check the RTL Viewer"]
    D --> E["5. Pin assignment (Pin Planner)<br/>+ clock constraint (.sdc)"]
    E --> F["6. Full compilation<br/>check timing: slack > 0"]
    F -- "negative slack" --> A
    F -- "OK" --> G["7. Program the board<br/>(.sof file through USB-Blaster)"]
    style B fill:#e3f1dc,color:#000,stroke:#2e7d32
    style F fill:#dbe7f7,color:#000,stroke:#2457a6
    style G fill:#dbe7f7,color:#000,stroke:#2457a6
```

> [!TIP]
> **Simulate first, synthesize later.** A simulation takes seconds and shows every internal signal; a compilation takes minutes and, on the board, you only see the LEDs. Finding a bug on the board is much harder.

| Page | Content |
|---|---|
| [Installation](install.md) | what to download, installing Quartus, ModelSim and the Cyclone V support, on Windows and Linux |
| [ModelSim](modelsim.md) | simulating with forced stimuli, with a testbench, with a `.do` script; useful tips |
| [Quartus Prime](quartus.md) | project, files, compilation steps, netlist viewers, pins, timing constraints and analysis, programming the board, command-line version |
| [Cheat sheet](../cheatsheet.md) | VHDL syntax and tool commands on one page |

## Editing the VHDL

Any text editor with VHDL syntax highlighting works. **Notepad++** (free, Windows) colours VHDL keywords and auto-completes. **VS Code** with a VHDL extension is another good choice. Save the files with the **`.vhd`** extension.
