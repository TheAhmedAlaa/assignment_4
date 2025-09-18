vlib work
vlog counter.sv counter_top.sv  +cover -covercells
vsim -voptargs=+acc work.top -cover
add wave *
coverage save top.ucdb -onexit
run -all