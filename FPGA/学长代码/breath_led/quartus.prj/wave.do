onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -label sim:/td_breath_led/Group1 -group {Region: sim:/td_breath_led} /td_breath_led/sys_clk
add wave -noupdate -expand -label sim:/td_breath_led/Group1 -group {Region: sim:/td_breath_led} /td_breath_led/sys_rst_n
add wave -noupdate -expand -label sim:/td_breath_led/Group1 -group {Region: sim:/td_breath_led} /td_breath_led/led_out
add wave -noupdate -expand -label sim:/td_breath_led/breath_led_inst/Group1 -group {Region: sim:/td_breath_led/breath_led_inst} /td_breath_led/breath_led_inst/sys_clk
add wave -noupdate -expand -label sim:/td_breath_led/breath_led_inst/Group1 -group {Region: sim:/td_breath_led/breath_led_inst} /td_breath_led/breath_led_inst/sys_rst_n
add wave -noupdate -expand -label sim:/td_breath_led/breath_led_inst/Group1 -group {Region: sim:/td_breath_led/breath_led_inst} -radix unsigned /td_breath_led/breath_led_inst/cnt_1s
add wave -noupdate -expand -label sim:/td_breath_led/breath_led_inst/Group1 -group {Region: sim:/td_breath_led/breath_led_inst} -radix unsigned /td_breath_led/breath_led_inst/cnt_1ms
add wave -noupdate -expand -label sim:/td_breath_led/breath_led_inst/Group1 -group {Region: sim:/td_breath_led/breath_led_inst} -radix unsigned /td_breath_led/breath_led_inst/cnt_1us
add wave -noupdate -expand -label sim:/td_breath_led/breath_led_inst/Group1 -group {Region: sim:/td_breath_led/breath_led_inst} /td_breath_led/breath_led_inst/cnt_en
add wave -noupdate /td_breath_led/breath_led_inst/led_out
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {10020 ns} 0}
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
WaveRestoreZoom {9212 ns} {10444 ns}
bookmark add wave bookmark1 {{0 ns} {9785 ns}} 0
bookmark add wave bookmark2 {{3 ns} {31 ns}} 0
