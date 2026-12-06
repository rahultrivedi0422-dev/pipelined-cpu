onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /alustim_tb/ALUControl
add wave -noupdate -radix sfixed /alustim_tb/A
add wave -noupdate -radix sfixed /alustim_tb/B
add wave -noupdate -radix sfixed /alustim_tb/Result
add wave -noupdate -radix sfixed /alustim_tb/test_val
add wave -noupdate /alustim_tb/Zero
add wave -noupdate /alustim_tb/Negative
add wave -noupdate /alustim_tb/Overflow
add wave -noupdate /alustim_tb/Carryout
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {21980544747 ps} 0}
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
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {63 ms}
