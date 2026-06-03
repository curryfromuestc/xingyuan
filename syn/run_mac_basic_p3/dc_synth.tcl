set search_path [concat $search_path {/home/public/app/synopsys/syn/O-2018.06-SP1/libraries/syn} ]
set target_library lsi_10k.db
set link_library "* lsi_10k.db dw_foundation.sldb"
analyze -format sverilog [list {/home/yanggl/code/xingyuan/rtl/mac_pkg.sv} {/home/yanggl/code/xingyuan/rtl/skid_buffer.sv} {/home/yanggl/code/xingyuan/rtl/mac_datapath.sv} {/home/yanggl/code/xingyuan/rtl/mac_unit.sv} {/home/yanggl/code/xingyuan/rtl/mac_unit_ooo.sv} {/home/yanggl/code/xingyuan/rtl/mac_syn_wrappers.sv}]
elaborate mac_basic_p3
current_design mac_basic_p3
link
create_clock -period 5.0 [get_ports clk]
if {[catch {compile_ultra}]} { compile }
change_names -rules verilog -hierarchy
write -format verilog -hierarchy -output {/home/yanggl/code/xingyuan/syn/run_mac_basic_p3/outputs/mac_basic_p3.v}
report_area -hierarchy > {/home/yanggl/code/xingyuan/syn/run_mac_basic_p3/reports/area.rpt}
report_timing > {/home/yanggl/code/xingyuan/syn/run_mac_basic_p3/reports/timing.rpt}
report_qor > {/home/yanggl/code/xingyuan/syn/run_mac_basic_p3/reports/qor.rpt}
exit
