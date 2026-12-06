onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /regstim_tb/ClockDelay
add wave -noupdate /regstim_tb/ReadRegister1
add wave -noupdate /regstim_tb/ReadRegister2
add wave -noupdate /regstim_tb/WriteRegister
add wave -noupdate /regstim_tb/WriteData
add wave -noupdate /regstim_tb/RegWrite
add wave -noupdate /regstim_tb/clk
add wave -noupdate /regstim_tb/ReadData1
add wave -noupdate /regstim_tb/ReadData2
add wave -noupdate /regstim_tb/i
add wave -noupdate {/regstim_tb/dut/reg_array[30]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[29]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[28]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[27]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[26]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[25]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[24]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[23]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[22]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[21]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[20]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[19]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[18]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[17]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[16]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[15]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[14]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[13]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[12]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[11]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[10]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[9]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[8]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[7]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[6]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[5]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[4]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[3]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[2]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[1]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/reg_array[0]/reg_instance/q}
add wave -noupdate {/regstim_tb/dut/registers[31]}
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {22703147838 ps} 0}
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
WaveRestoreZoom {22638264014 ps} {23090091368 ps}
