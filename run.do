# Questa/ModelSim with UVM and SVA support.
# Run from the repository root. The UVM library and macro include path
# must be available in the simulator installation.
if {![file exists work]} { vlib work }
vlog -sv -f files.f
vsim -voptargs=+acc tb
run -all
