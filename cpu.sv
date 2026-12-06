`timescale 1ps/1ps

module cpu (
    input logic clk,
    input logic reset
);
    logic [31:0] instruction_id;
    logic valid_id;
    logic [4:0] source_a_id, source_b_id;
    logic valid_ex, reg_write_ex, flag_write_ex, mem_read_ex;
    logic [4:0] write_register_ex;
    logic valid_mem, reg_write_mem, mem_read_mem, mem_write_mem;
    logic [4:0] write_register_mem;
    logic valid_wb, reg_write_wb;
    logic reg_write_enable_wb, flag_write_enable_ex, mem_read_enable_mem, mem_write_enable_mem;
    logic negative, overflow, alu_zero;
    logic negative_id, overflow_id, zero_id;
    logic [2:0] alu_control;
    logic reg_write, flag_write, mem_read, mem_write;
    logic branch_taken, branch_with_link, branch_to_register;
    logic use_imm19, use_mem_offset, read_rd, alu_b_from_reg;
    logic [1:0] forward_a_select_id, forward_b_select_id;

    datapath data_path (
        .clk(clk), .reset(reset), .instruction_id(instruction_id), .valid_id(valid_id),
        .source_a_id(source_a_id), .source_b_id(source_b_id),
        .valid_ex(valid_ex), .reg_write_ex(reg_write_ex), .flag_write_ex(flag_write_ex),
        .mem_read_ex(mem_read_ex),
        .write_register_ex(write_register_ex),
        .valid_mem(valid_mem), .reg_write_mem(reg_write_mem), .write_register_mem(write_register_mem),
        .valid_wb(valid_wb), .reg_write_wb(reg_write_wb),
        .mem_read_mem(mem_read_mem), .mem_write_mem(mem_write_mem),
        .reg_write_enable_wb(reg_write_enable_wb), .flag_write_enable_ex(flag_write_enable_ex),
        .mem_read_enable_mem(mem_read_enable_mem), .mem_write_enable_mem(mem_write_enable_mem),
        .negative(negative), .overflow(overflow), .alu_zero(alu_zero),
        .negative_id(negative_id), .overflow_id(overflow_id), .zero_id(zero_id),
        .alu_control(alu_control), .reg_write(reg_write), .flag_write(flag_write),
        .mem_read(mem_read), .mem_write(mem_write), .branch_taken(branch_taken),
        .branch_with_link(branch_with_link), .branch_to_register(branch_to_register),
        .use_imm19(use_imm19), .use_mem_offset(use_mem_offset), .read_rd(read_rd),
        .alu_b_from_reg(alu_b_from_reg),
        .forward_a_select_id(forward_a_select_id), .forward_b_select_id(forward_b_select_id)
    );

    controller control (
        .reset(reset), .instruction_id(instruction_id), .valid_id(valid_id),
        .source_a_id(source_a_id), .source_b_id(source_b_id),
        .valid_ex(valid_ex), .reg_write_ex(reg_write_ex), .flag_write_ex(flag_write_ex),
        .mem_read_ex(mem_read_ex),
        .write_register_ex(write_register_ex),
        .valid_mem(valid_mem), .reg_write_mem(reg_write_mem), .write_register_mem(write_register_mem),
        .valid_wb(valid_wb), .reg_write_wb(reg_write_wb),
        .mem_read_mem(mem_read_mem), .mem_write_mem(mem_write_mem),
        .reg_write_enable_wb(reg_write_enable_wb), .flag_write_enable_ex(flag_write_enable_ex),
        .mem_read_enable_mem(mem_read_enable_mem), .mem_write_enable_mem(mem_write_enable_mem),
        .negative(negative_id), .overflow(overflow_id), .zero_id(zero_id),
        .alu_control(alu_control), .reg_write(reg_write), .flag_write(flag_write),
        .mem_read(mem_read), .mem_write(mem_write), .branch_taken(branch_taken),
        .branch_with_link(branch_with_link), .branch_to_register(branch_to_register),
        .use_imm19(use_imm19), .use_mem_offset(use_mem_offset), .read_rd(read_rd),
        .alu_b_from_reg(alu_b_from_reg),
        .forward_a_select_id(forward_a_select_id), .forward_b_select_id(forward_b_select_id)
    );
endmodule
