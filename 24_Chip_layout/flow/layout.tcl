set P LIBRARY_PATH
read_lef $P/lef/sky130_fd_sc_hd.tlef
read_lef $P/lef/sky130_fd_sc_hd_merged.lef
read_liberty $P/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_verilog net.v
link_design chip
read_sdc chip.sdc
source $P/setRC.tcl
set_dont_use {*probe* *lpflow*}
initialize_floorplan -utilization 58 -aspect_ratio 1 -core_space 10 -site unithd
source $P/make_tracks.tcl
place_pins -hor_layers met3 -ver_layers met2
tapcell -distance 14 -tapcell_master sky130_fd_sc_hd__tapvpwrvgnd_1
source gc.tcl
source $P/pdn.tcl
pdngen
global_placement -density 0.80 -pad_left 1 -pad_right 1
estimate_parasitics -placement
write_def place.def
repair_design
repair_tie_fanout -separation 5 sky130_fd_sc_hd__conb_1/HI
repair_tie_fanout -separation 5 sky130_fd_sc_hd__conb_1/LO
detailed_placement
clock_tree_synthesis -root_buf sky130_fd_sc_hd__clkbuf_16 -buf_list "sky130_fd_sc_hd__clkbuf_4 sky130_fd_sc_hd__clkbuf_8" -sink_clustering_enable
set_propagated_clock [all_clocks]
detailed_placement
estimate_parasitics -placement
repair_timing -setup
repair_timing -hold
detailed_placement
filler_placement "sky130_fd_sc_hd__fill_1 sky130_fd_sc_hd__fill_2 sky130_fd_sc_hd__fill_4 sky130_fd_sc_hd__fill_8"
check_placement -verbose
write_db placed.odb
write_def placed.def
set_routing_layers -signal met1-met5 -clock met3-met5
pin_access
global_route -guide_file route.guide -congestion_iterations 50 -allow_congestion
estimate_parasitics -global_routing
report_worst_slack -max
report_worst_slack -min
report_tns
report_design_area
report_power
report_checks -path_delay max
detailed_route -output_drc drc.rpt -output_maze maze.log -droute_end_iter 40 -verbose 1
write_db final.odb
write_def final.def
write_verilog final.v
puts "ALLDONE"
