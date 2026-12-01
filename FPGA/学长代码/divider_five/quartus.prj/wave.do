onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /td_divider_five/divider_five_inst/sys_clk
add wave -noupdate /td_divider_five/divider_five_inst/sys_rst_n
add wave -noupdate /td_divider_five/divider_five_inst/clk_flag
add wave -noupdate /td_divider_five/divider_five_inst/cnt
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {200 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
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
WaveRestoreZoom {152 ns} {456 ns}
bookmark add wave bookmark18 {{3 ns} {31 ns}} 0
bookmark add wave bookmark19 {{0 ns} {9785 ns}} 0
