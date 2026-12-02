# ModelSim: simulating before synthesis

*Simulation pré-synthèse avec ModelSim*

**Simulating** means applying values to the inputs of a component and checking that its outputs are the expected ones. In this module, simulation is done **before synthesis** (*pré-synthèse*, the "functional simulation" of [1.10](../01-fpga-intro.md#110-the-design-flow-from-vhdl-to-the-board)): it's fast and finds most errors.

ModelSim can be launched from Quartus, but it's simpler and **much faster to use it directly**: launched from Quartus it recompiles many extra files, while directly it only compiles your design files.

Three ways to simulate, from the most manual to the most efficient:

| Method | Inputs given by | Checking | When |
|---|---|---|---|
| 1. Forced stimuli | GUI clicks or `force` commands | your eyes on the waveform | a tiny combinational block |
| 2. Testbench | a VHDL file (`_tb.vhd`) | waveform, or `assert` (self-checking) | **always**, as soon as there is a clock |
| 3. `.do` script | the testbench | same | to rerun in one command after each change |

Launch ModelSim: Windows **Start menu ▸ ModelSim**; Linux: `vsim` in a terminal.

---

## The common first steps

1. **Go to your folder**: *File ▸ Change Directory* → the folder of your VHDL files.
2. **Create the working library**: *File ▸ New ▸ Library*, keep *"a new library and a logical mapping to it"*, name **`work`** (library name and physical name), OK. (Command: `vlib work`.)
3. **Compile**: *Compile ▸ Compile*, choose a file, *Compile*. Errors appear in the **Transcript** window at the bottom (*View ▸ Transcript* if hidden). Repeat for each file, then *Done*. (Command: `vcom -93 file.vhd`.)

> [!IMPORTANT]
> **Compile order: lowest level first, top level last.** Packages, then the components, then the top-level, then the testbench. A file that uses a component or a package can only be compiled after it.

---

## Method 1: forcing the inputs

Example: a component with 3 inputs A, B, C and one output $Y = \overline{A} + \overline{B} + \overline{C}$.

1. *Simulate ▸ Start Simulation*, expand `work`, click the entity, OK.
2. *View ▸ Wave*, then drag the signals from the **Objects** window (*View ▸ Objects*) into the **Wave** window.
3. Right-click an input in the Wave window:
    - **Force**: a constant value,
    - **Clock**: a periodic square signal.
4. **Give a value to every input**, otherwise they stay at `U`.
5. Advance the simulation: type a duration in the field next to the **Run** button (default 100 ps) and click it.

**Trick to test all the combinations of a combinational block**: make each input a clock whose period is **double** the previous one, starting with the **falling** edge (so that it starts at 0). A: 100, B: 200, C: 400. In 400 the inputs C B A go through 000, 001, … 111.

The same thing with commands, in the Transcript (`code/tools/force-stimuli/force.do`):

```tcl
force A 0 0, 1 50ns  -repeat 100ns    ;# 0 at t=0, 1 at 50 ns, repeat every 100 ns
force B 0 0, 1 100ns -repeat 200ns
force C 0 0, 1 200ns -repeat 400ns
run 400ns
```

Result: Y = 1 everywhere except when A = B = C = 1, where Y = 0.

> [!NOTE]
> Force and Clock commands only show on the waveform **after you advance** the simulation (`run`). Without a unit, durations are in the simulator's resolution (ps by default): write `10ns` explicitly.

End: *Simulate ▸ End Simulation*.

---

## Method 2: a testbench

The testbench is a VHDL file that **generates the stimuli** for your design; when it also **checks the outputs** (`assert`), it is **self-checking** (*auto-vérifiant*). How to write it: [2.7](../02-vhdl-basics/simulation.md).

1. Same first steps; compile the **design** (`design.vhd`) and **then** the testbench (`design_tb.vhd`).
2. *Simulate ▸ Start Simulation* → select **the testbench**, not the design.
3. *View ▸ Objects*, *View ▸ Wave*, drag the signals.
4. *Simulate ▸ Run ▸ Run -All*.

> [!WARNING]
> `run -all` only stops if **every process ends with `wait;`** (and the clock stops). A clock process like `Clk <= not Clk after 10 ns;` runs **forever**: then use *Simulate ▸ Break* to stop, or run for a fixed time (`run 1 us`). The examples of this site stop their clock with a `Done` flag.

---

## Method 3: a `.do` script (*script de simulation Tcl*)

Retyping all those clicks after every change wastes time. A **script** does all the steps at once. It is written in **Tcl** (the scripting language of FPGA tools); lines starting with `#` are comments.

```tcl
# create the working library
vlib work

# compile: ORDER MATTERS (package, components, top level, testbench)
vcom -93 counter_pkg.vhd
vcom -93 counter.vhd
vcom -93 counter_tb.vhd

# simulate the TESTBENCH: entity name (architecture name), not file name
vsim counter_tb(RTL)

# show all the signals of the testbench
view signals
add wave *

# run until all processes are waiting forever
run -all
```

Save it as `simu.do` **in the same folder** as the VHDL files. In ModelSim: *File ▸ Change Directory* to that folder, then type in the Transcript:

```tcl
do simu.do
```

Every folder of `code/` contains such a script. Useful variants:

| Command | Effect |
|---|---|
| `vcom -2008 file.vhd` | compile in VHDL-2008 ([4.4](../04-advanced/vhdl-2008.md)) |
| `add wave /tb/U1/State` | add an internal signal of the instance `U1` |
| `add wave -radix hexadecimal Data` | show a vector in hexadecimal (also `unsigned`, `decimal`, `binary`) |
| `run 500 ns` | advance by a fixed time |
| `restart -f` | back to time 0, keeping the waveform window |
| `vsim -c -do "do simu.do; quit -f"` | console only, without GUI (terminal) |

---

## Tips

| Problem | Solution |
|---|---|
| A window is missing | *View* menu, choose the window |
| Where are the compilation errors? | *View ▸ Transcript* |
| See the whole simulation at once | click in the Wave window, then the **blue magnifier** ("zoom full") |
| You forgot a signal in the waveform | add it, then **restart**: *Simulate ▸ Restart*, OK, then run again (or rerun the script). Just running further would show wrong values for the beginning |
| Jump to a given time | click the time written next to *Cursor 1* at the bottom of the Wave window and type the time |
| Measure a duration (a bit time, a period…) | add a 2nd cursor (button next to *Now*): the time **between the two cursors** is displayed |
| Edit a file inside ModelSim | *Library* tab ▸ `work` ▸ right-click the file ▸ *Edit* |
| Comment a block | select it, *Source ▸ More ▸ Comment Selected* (and *Uncomment Selected*) |
| Signals stay `U` | an input was never given a value, or the reset was never applied |
| `run -all` never returns | a process without final `wait;`, or a free-running clock |
