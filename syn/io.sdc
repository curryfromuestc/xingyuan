# I/O timing constraints for the streaming MAC unit.
# Used by the lab DC flow (make dc). The hardware-debug-skill dc-synth path
# applies create_clock from its CLI args; this file documents the full intent:
# a constrained clock plus modest I/O delays so input/output paths are timed.

# Clock: adjust period per PPA target.
create_clock -name clk -period 3.0 [get_ports clk]
set_clock_uncertainty 0.10 [get_clocks clk]

# 0.5 ns external I/O delay budget on all data/handshake ports.
set _inputs  [remove_from_collection [all_inputs] [get_ports clk]]
set_input_delay  0.5 -clock clk $_inputs
set_output_delay 0.5 -clock clk [all_outputs]

# Reset is asynchronous; do not time it.
set_false_path -from [get_ports rst_n]
