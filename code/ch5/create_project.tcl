# Creates a Quartus project for the DE1-SoC, with pins and clock constraint.
# Usage (from a folder holding the VHDL files, de1soc_pins.tcl and de1soc.sdc):
#   quartus_sh -t create_project.tcl <project> <top_entity> <file1.vhd> <file2.vhd> ...
# Then compile with:
#   quartus_sh --flow compile <project>
package require ::quartus::project

set name  [lindex $argv 0]
set top   [lindex $argv 1]
set files [lrange $argv 2 end]

project_new $name -overwrite
set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CSEMA5F31C6
set_global_assignment -name TOP_LEVEL_ENTITY $top
set_global_assignment -name VHDL_INPUT_VERSION VHDL_1993
foreach f $files {
    set_global_assignment -name VHDL_FILE $f
}
set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files
set_global_assignment -name SDC_FILE de1soc.sdc
source de1soc_pins.tcl
project_close
