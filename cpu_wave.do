onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /cpu_tb/clk
add wave -noupdate /cpu_tb/dut/data_path/rf_clk
add wave -noupdate /cpu_tb/reset
add wave -noupdate -radix unsigned /cpu_tb/dut/data_path/pc_if
add wave -noupdate -radix unsigned /cpu_tb/dut/data_path/pc_plus4_if
add wave -noupdate -radix hexadecimal /cpu_tb/dut/data_path/instruction_if
add wave -noupdate -radix unsigned /cpu_tb/dut/data_path/pc_id
add wave -noupdate -radix unsigned /cpu_tb/dut/data_path/pc_plus4_id
add wave -noupdate /cpu_tb/dut/data_path/branch_to_register
add wave -noupdate /cpu_tb/dut/data_path/branch_taken
add wave -noupdate /cpu_tb/dut/data_path/branch_with_link
add wave -noupdate -radix unsigned /cpu_tb/dut/data_path/selected_branch_target
add wave -noupdate -radix unsigned /cpu_tb/dut/data_path/next_pc
add wave -noupdate -radix hexadecimal /cpu_tb/dut/control/instruction_id
add wave -noupdate /cpu_tb/dut/control/valid_id
add wave -noupdate -radix unsigned /cpu_tb/dut/control/source_a_id
add wave -noupdate -radix unsigned /cpu_tb/dut/control/source_b_id
add wave -noupdate /cpu_tb/dut/control/uses_source_a_id
add wave -noupdate /cpu_tb/dut/control/uses_source_b_id
add wave -noupdate /cpu_tb/dut/control/match_a_ex
add wave -noupdate /cpu_tb/dut/control/match_b_ex
add wave -noupdate /cpu_tb/dut/control/match_a_mem
add wave -noupdate /cpu_tb/dut/control/match_b_mem
add wave -noupdate /cpu_tb/dut/control/source_a_pending_id
add wave -noupdate /cpu_tb/dut/control/source_b_pending_id
add wave -noupdate -radix binary /cpu_tb/dut/control/forward_a_select_id
add wave -noupdate -radix binary /cpu_tb/dut/control/forward_b_select_id
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/read_data1
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/read_data2
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/forwarded_a_id
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/forwarded_b_id
add wave -noupdate /cpu_tb/dut/data_path/zero_id
add wave -noupdate /cpu_tb/dut/data_path/valid_ex
add wave -noupdate -radix unsigned /cpu_tb/dut/data_path/pc_plus4_ex
add wave -noupdate /cpu_tb/dut/data_path/branch_with_link_ex
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/read_data1_ex
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/read_data2_ex
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/alu_immediate_ex
add wave -noupdate -radix binary /cpu_tb/dut/data_path/alu_control_ex
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/alu_result
add wave -noupdate -radix unsigned /cpu_tb/dut/data_path/write_register_ex
add wave -noupdate /cpu_tb/dut/data_path/reg_write_ex
add wave -noupdate /cpu_tb/dut/data_path/mem_read_ex
add wave -noupdate /cpu_tb/dut/data_path/flag_write_ex
add wave -noupdate /cpu_tb/dut/data_path/flag_write_enable_ex
add wave -noupdate /cpu_tb/dut/data_path/alu_negative
add wave -noupdate /cpu_tb/dut/data_path/alu_zero
add wave -noupdate /cpu_tb/dut/data_path/alu_carry
add wave -noupdate /cpu_tb/dut/data_path/alu_overflow
add wave -noupdate /cpu_tb/dut/data_path/negative_id
add wave -noupdate /cpu_tb/dut/data_path/overflow_id
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/result_ex
add wave -noupdate /cpu_tb/dut/data_path/valid_mem
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/result_mem
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/store_data_mem
add wave -noupdate -radix unsigned /cpu_tb/dut/data_path/write_register_mem
add wave -noupdate /cpu_tb/dut/data_path/reg_write_mem
add wave -noupdate /cpu_tb/dut/data_path/mem_read_mem
add wave -noupdate /cpu_tb/dut/data_path/mem_write_mem
add wave -noupdate /cpu_tb/dut/data_path/mem_read_enable_mem
add wave -noupdate /cpu_tb/dut/data_path/mem_write_enable_mem
add wave -noupdate -radix unsigned /cpu_tb/dut/data_path/dmem/xfer_size
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/mem_read_data
add wave -noupdate /cpu_tb/dut/data_path/valid_wb
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/writeback_data_wb
add wave -noupdate -radix unsigned /cpu_tb/dut/data_path/write_register_wb
add wave -noupdate /cpu_tb/dut/data_path/reg_write_wb
add wave -noupdate /cpu_tb/dut/data_path/reg_write_enable_wb
add wave -noupdate /cpu_tb/dut/data_path/reg_write
add wave -noupdate -radix unsigned -childformat {{{/cpu_tb/dut/data_path/write_register[4]} -radix unsigned} {{/cpu_tb/dut/data_path/write_register[3]} -radix unsigned} {{/cpu_tb/dut/data_path/write_register[2]} -radix unsigned} {{/cpu_tb/dut/data_path/write_register[1]} -radix unsigned} {{/cpu_tb/dut/data_path/write_register[0]} -radix unsigned}} -subitemconfig {{/cpu_tb/dut/data_path/write_register[4]} {-radix unsigned} {/cpu_tb/dut/data_path/write_register[3]} {-radix unsigned} {/cpu_tb/dut/data_path/write_register[2]} {-radix unsigned} {/cpu_tb/dut/data_path/write_register[1]} {-radix unsigned} {/cpu_tb/dut/data_path/write_register[0]} {-radix unsigned}} /cpu_tb/dut/data_path/write_register
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/writeback_data
add wave -noupdate -radix decimal /cpu_tb/dut/data_path/rf/registers
add wave -noupdate /cpu_tb/dut/data_path/negative
add wave -noupdate /cpu_tb/dut/data_path/zero
add wave -noupdate /cpu_tb/dut/data_path/carry
add wave -noupdate /cpu_tb/dut/data_path/overflow
add wave -noupdate -radix hexadecimal /cpu_tb/dut/data_path/dmem/mem
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {20302120 ps} 0}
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
WaveRestoreZoom {0 ps} {41000 ns}
