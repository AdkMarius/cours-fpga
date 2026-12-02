# Installing Quartus Prime and ModelSim

*Installation des logiciels*

> [!WARNING]
> The download and the installation need **a lot of disk space** (count about 15–20 GB). Windows is the simplest platform.

## What to download

On Intel's FPGA download site, choose **Quartus Prime Lite Edition, version 20.1**, for your OS, open the **"Individual Files"** tab and download **three files** (a free Intel account is required):

| File | What it is |
|---|---|
| Quartus Prime Lite Edition | the development environment (synthesis, place & route, programmer) |
| ModelSim-Intel FPGA Edition | the simulator (installed as **Starter Edition**, free) |
| Cyclone V device support (`.qdz` file) | the description of the FPGA family of the DE1-SoC |

> [!IMPORTANT]
> Take **the same version (20.1)** for the three files. Quartus can't use a device file from another version.

## Windows

1. Run the **Quartus Prime Lite 20.1** installer. At the end it says that the **driver was not installed**: that's not a problem, it is installed later, when you first connect the board (see [Programming the board](quartus.md#8-program-the-board)).
2. Run the **ModelSim** installer and select the **Starter Edition** (free version).
3. Add the **Cyclone V** support: in the Windows menu, launch **Device Installer (Quartus Prime 20.1)**, give the path of the downloaded `.qdz` file, click *Next*, tick **Devices**, then *Next* and confirm.
4. **Check**: launch Quartus Prime Lite, select **"Run the Quartus Prime Software"**, then OK. It often has to be done **twice** before the software opens. Check that no error window appears.

Default install folder: `C:\intelFPGA_lite\20.1\`, with `quartus\` and `modelsim_ase\` inside.

## Linux (Ubuntu)

Quartus works well on Linux. **ModelSim is harder**: it often refuses to start because some **32-bit system libraries** are missing.

1. Put the downloaded files in `~/intelFPGA_lite/20.1`.
2. Make the two `.run` files executable: `chmod +x *.run`.
3. Install Quartus Prime Lite, then ModelSim (choose **Starter Edition**).
4. Launch Quartus with `~/intelFPGA_lite/20.1/quartus/bin/quartus --64bit`, go to **Tools ▸ Install Devices** and give the path of the `.qdz` file.
5. Check ModelSim with `~/intelFPGA_lite/20.1/modelsim_ase/bin/vsim`.

If ModelSim doesn't start:

- the cause is usually **missing 32-bit libraries** (for example `libXft`, `libncurses`), an incompatibility with your Ubuntu version, or the launch script that needs adapting;
- note your version with `lsb_release -a`, then search for the error message together with that version.

## macOS

Quartus and ModelSim **don't run natively on macOS**. Use a Windows virtual machine (Parallels on Apple Silicon, or VirtualBox), or an Ubuntu virtual machine with the tools installed.

## Check the whole chain

Run any example of `code/` in a terminal (paths for Windows):

```text
cd code/ch5/02-uart
C:\intelFPGA_lite\20.1\modelsim_ase\win32aloem\vsim -c -do "do simu.do; quit -f"
```

The transcript must end with `uart_tb finished` and `Errors: 0`.
