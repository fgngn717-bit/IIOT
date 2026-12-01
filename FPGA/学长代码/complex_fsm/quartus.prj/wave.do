onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -label sim:/td_complex_fsm/Group1 -group {Region: sim:/td_complex_fsm} /td_complex_fsm/sys_clk
add wave -noupdate -expand -label sim:/td_complex_fsm/Group1 -group {Region: sim:/td_complex_fsm} /td_complex_fsm/sys_rst_n
add wave -noupdate -expand -label sim:/td_complex_fsm/Group1 -group {Region: sim:/td_complex_fsm} /td_complex_fsm/pi_money_half
add wave -noupdate -expand -label sim:/td_complex_fsm/Group1 -group {Region: sim:/td_complex_fsm} /td_complex_fsm/pi_money_one
add wave -noupdate -expand -label sim:/td_complex_fsm/Group1 -group {Region: sim:/td_complex_fsm} /td_complex_fsm/random_data
add wave -noupdate -expand -label sim:/td_complex_fsm/Group1 -group {Region: sim:/td_complex_fsm} /td_complex_fsm/po_cloa
add wave -noupdate -expand -label sim:/td_complex_fsm/Group1 -group {Region: sim:/td_complex_fsm} /td_complex_fsm/po_money
add wave -noupdate -expand -label sim:/td_complex_fsm/Group1 -group {Region: sim:/td_complex_fsm} /td_complex_fsm/state
add wave -noupdate -expand -label sim:/td_complex_fsm/Group1 -group {Region: sim:/td_complex_fsm} /td_complex_fsm/pi_money
add wave -noupdate -expand -label sim:/td_complex_fsm/complex_fsm_inst/Group1 -group {Region: sim:/td_complex_fsm/complex_fsm_inst} /td_complex_fsm/complex_fsm_inst/sys_clk
add wave -noupdate -expand -label sim:/td_complex_fsm/complex_fsm_inst/Group1 -group {Region: sim:/td_complex_fsm/complex_fsm_inst} /td_complex_fsm/complex_fsm_inst/sys_rst_n
add wave -noupdate -expand -label sim:/td_complex_fsm/complex_fsm_inst/Group1 -group {Region: sim:/td_complex_fsm/complex_fsm_inst} /td_complex_fsm/complex_fsm_inst/pi_money_half
add wave -noupdate -expand -label sim:/td_complex_fsm/complex_fsm_inst/Group1 -group {Region: sim:/td_complex_fsm/complex_fsm_inst} /td_complex_fsm/complex_fsm_inst/pi_money_one
add wave -noupdate -expand -label sim:/td_complex_fsm/complex_fsm_inst/Group1 -group {Region: sim:/td_complex_fsm/complex_fsm_inst} /td_complex_fsm/complex_fsm_inst/po_cloa
add wave -noupdate -expand -label sim:/td_complex_fsm/complex_fsm_inst/Group1 -group {Region: sim:/td_complex_fsm/complex_fsm_inst} /td_complex_fsm/complex_fsm_inst/po_money
add wave -noupdate -expand -label sim:/td_complex_fsm/complex_fsm_inst/Group1 -group {Region: sim:/td_complex_fsm/complex_fsm_inst} /td_complex_fsm/complex_fsm_inst/state
add wave -noupdate -expand -label sim:/td_complex_fsm/complex_fsm_inst/Group1 -group {Region: sim:/td_complex_fsm/complex_fsm_inst} /td_complex_fsm/complex_fsm_inst/pi_money
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {159 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ns} {612 ns}
bookmark add wave bookmark0 {{3 ns} {31 ns}} 0
