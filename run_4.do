vlib work
vlog config_reg_buggy_questa.svp buggy.sv  +cover -covercells
vsim -voptargs=+acc work.buggy -cover
add wave *
coverage save buggy.ucdb -onexit
run -all