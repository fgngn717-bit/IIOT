onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /td_filp_flop/sys_clk
add wave -noupdate /td_filp_flop/sys_rst_n
add wave -noupdate /td_filp_flop/key_in
add wave -noupdate /td_filp_flop/led_out
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {230 ns} 0}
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
bookmark add wave bookmark1 {{3 ns} {31 ns}} 0
bookmark add wave bookmark2 {{0 ns} {9785 ns}} 0
