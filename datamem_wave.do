onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /datamem_tb/clk
add wave -noupdate -radix unsigned /datamem_tb/address
add wave -noupdate -radix unsigned /datamem_tb/xfer_size
add wave -noupdate /datamem_tb/write_enable
add wave -noupdate /datamem_tb/read_enable
add wave -noupdate -radix hexadecimal /datamem_tb/write_data
add wave -noupdate -radix hexadecimal /datamem_tb/read_data
add wave -noupdate -radix hexadecimal /datamem_tb/dut/mem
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
WaveRestoreZoom {49602499050 ps} {49602500050 ps}
