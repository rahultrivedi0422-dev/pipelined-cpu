onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /mux64_32_1_tb/in
add wave -noupdate /mux64_32_1_tb/sel
add wave -noupdate /mux64_32_1_tb/y
add wave -noupdate /mux64_32_1_tb/i
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 0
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
configure wave -timelineunits ps
update
WaveRestoreZoom {5050 ps} {6050 ps}
