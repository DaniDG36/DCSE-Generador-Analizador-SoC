set root [file normalize [file join [file dirname [info script]] ../..]]
create_project Practica_Final [file normalize ./build] -part xc7z010clg400-1
set_property target_language VHDL [current_project]
set_property ip_repo_paths [list [file join $root Hardware AXI_IP]] [current_project]
update_ip_catalog
import_files -norecurse [file join $root Hardware Block_Design design_1.bd]
read_xdc [file join $root Hardware Constraints Zybo-Z7-10-Master.xdc]
set bd [get_files design_1.bd]
open_bd_design $bd
validate_bd_design
generate_target all $bd
add_files -norecurse [make_wrapper -files $bd -top]
set_property top design_1_wrapper [current_fileset]
update_compile_order -fileset sources_1
