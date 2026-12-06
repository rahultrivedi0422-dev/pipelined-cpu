`timescale 1ps/1ps

module datapath (
    input logic clk,
    input logic reset,
    // Controls for the instruction currently in ID.
    input logic [2:0] alu_control,
    input logic reg_write, flag_write, mem_read, mem_write,
    // Write/memory enables already check validity and reset.
    input logic reg_write_enable_wb, flag_write_enable_ex,
    input logic mem_read_enable_mem, mem_write_enable_mem,
    // ID branch decisions, operand choices, and forwarding selections.
    input logic branch_taken, branch_with_link, branch_to_register,
    input logic use_imm19, use_mem_offset, read_rd, alu_b_from_reg,
    input logic [1:0] forward_a_select_id, forward_b_select_id,
    // Send the ID instruction and register numbers to the controller.
    output logic [31:0] instruction_id,
    output logic valid_id,
    output logic [4:0] source_a_id, source_b_id,
    // Stage status for the controller's forwarding and write checks.
    output logic valid_ex, reg_write_ex, flag_write_ex, mem_read_ex,
    output logic [4:0] write_register_ex,
    output logic valid_mem, reg_write_mem, mem_read_mem, mem_write_mem,
    output logic [4:0] write_register_mem,
    output logic valid_wb, reg_write_wb,
    output logic negative, overflow, alu_zero,
    output logic negative_id, overflow_id, zero_id
);
    localparam logic [4:0] LINK_REGISTER = 5'd30;

    // Stage suffixes: _if, _id, _ex, _mem, _wb.
    // Pipeline registers update on rising clk; reset clears valid bits.

    // IF: the PC and instruction being fetched.
    logic [63:0] pc_if, next_pc, pc_plus4_if;
    logic [31:0] instruction_if;

    // ID: register reads, forwarded values, immediates, and branch targets.
    logic [63:0] pc_id, pc_plus4_id;
    logic [63:0] branch_target, selected_branch_target;
    logic [63:0] branch_offset, branch_offset26, branch_offset19;
    logic [4:0] read_register2, write_register;
    // read_data1 and read_data2 come straight from the register file.
    logic [63:0] read_data1, read_data2, imm12, imm9, alu_immediate;
    // Register values after EX/MEM forwarding.
    logic [63:0] forwarded_a_id, forwarded_b_id;
    logic [15:0] zero_group_id;
    logic [3:0] zero_block_id;

    // EX: saved ID inputs and the current ALU result.
    logic [63:0] read_data1_ex, read_data2_ex, alu_immediate_ex, pc_plus4_ex;
    logic [2:0] alu_control_ex;
    logic alu_b_from_reg_ex, branch_with_link_ex;
    logic mem_write_ex;
    logic [63:0] alu_b, alu_result, result_ex;
    logic alu_negative, alu_carry, alu_overflow;
    // Saved Z and C; saved N and V are output ports.
    logic zero, carry;

    // MEM: the saved EX result/address, store data, and selected result.
    logic [63:0] result_mem, store_data_mem, mem_read_data, writeback_data;

    // WB: the saved result and the register number it belongs to.
    logic [63:0] writeback_data_wb;
    logic [4:0] write_register_wb;
    logic rf_clk;

    genvar i, j;

    // Write the register file 50 ps after clk falls, before ID/EX captures.
    not #50 register_clock_inverter (rf_clk, clk);

    // IF: fetch the instruction.
    // The PC updates on rising clk and returns to zero on reset.
    generate
        for (i = 0; i < 64; i++) begin : pc_register
            // Choose the next PC: PC+4 or the branch target.
            mux2_1 pc_mux (.y(next_pc[i]), .a(pc_plus4_if[i]), .b(selected_branch_target[i]), .sel(branch_taken));
            D_FF pc_bit (.q(pc_if[i]), .d(next_pc[i]), .reset(reset), .clk(clk));
        end
    endgenerate

    // PC+4 is the next instruction address.
    Adder64Bit pc_incrementer (.A(pc_if), .B(64'd4), .Cout(), .Sum(pc_plus4_if), .Sel(1'b0), .Overflow());

    // Read the instruction at the current PC.
    instructmem imem (.address(pc_if), .instruction(instruction_if), .clk(clk));

    // IF/ID: save instruction and PC values; keep the branch delay slot.
    // Reset clears the valid bit.
    D_FF if_id_valid (.q(valid_id), .d(1'b1), .reset(reset), .clk(clk));

    generate
        // Save PC and PC+4 for ID.
        for (i = 0; i < 64; i++) begin : if_id_pc
            D_FF pc_bit (.q(pc_id[i]), .d(pc_if[i]), .reset(reset), .clk(clk));
            D_FF pc_plus4_bit (.q(pc_plus4_id[i]), .d(pc_plus4_if[i]), .reset(reset), .clk(clk));
        end

        // Save the instruction for ID.
        for (i = 0; i < 32; i++) begin : if_id_instruction
            D_FF instruction_bit (.q(instruction_id[i]), .d(instruction_if[i]),
                                  .reset(reset), .clk(clk));
        end
    endgenerate

    // ID: choose register numbers; the shared register file is below.
    assign source_a_id = instruction_id[9:5];
    assign source_b_id = read_register2;

    // ADDI: fill the upper bits of the 12-bit immediate with zeros.
    assign imm12 = {52'b0, instruction_id[21:10]};
    // LDUR/STUR: keep the sign of the 9-bit byte offset.
    assign imm9 = {{55{instruction_id[20]}}, instruction_id[20:12]};
    // Branch offsets: keep the sign and shift left by 2 for byte addresses.
    assign branch_offset26 = {{36{instruction_id[25]}}, instruction_id[25:0], 2'b00};
    assign branch_offset19 = {{43{instruction_id[23]}}, instruction_id[23:5], 2'b00};

    generate
        // Choose the ADDI immediate or load/store offset.
        for (j = 0; j < 64; j++) begin : id_immediate_select
            mux2_1 immediate_mux (.y(alu_immediate[j]), .a(imm12[j]), .b(imm9[j]), .sel(use_mem_offset));
        end

        // Read Rm for ADDS/SUBS, or Rd for CBZ/STUR/BR.
        for (j = 0; j < 5; j++) begin : read_register2_select
            mux2_1 read_mux (.y(read_register2[j]), .a(instruction_id[16+j]),
                            .b(instruction_id[j]), .sel(read_rd));
        end

        // BL writes X30; other register writes use Rd.
        for (j = 0; j < 5; j++) begin : write_register_select
            mux2_1 write_reg_mux (.y(write_register[j]), .a(instruction_id[j]), .b(LINK_REGISTER[j]),
                                  .sel(branch_with_link));
        end

        for (i = 0; i < 64; i++) begin : branch_select
            // Use a 26-bit offset for B/BL or a 19-bit offset for B.LT/CBZ.
            mux2_1 offset_mux (.y(branch_offset[i]), .a(branch_offset26[i]), .b(branch_offset19[i]),
                               .sel(use_imm19));
            // BR jumps to the value in forwarded register B.
            mux2_1 register_pc_mux (.y(selected_branch_target[i]), .a(branch_target[i]), .b(forwarded_b_id[i]),
                                    .sel(branch_to_register));
        end
    endgenerate

    // Branch target = ID PC + offset, using a separate adder.
    Adder64Bit branch_adder (.A(pc_id), .B(branch_offset),
                            .Cout(), .Sum(branch_target), .Sel(1'b0), .Overflow());

    // B.LT uses EX's N/V during a flag update; otherwise, use saved flags.
    mux2_1 n_branch_mux (.y(negative_id), .a(negative), .b(alu_negative), .sel(flag_write_enable_ex));
    mux2_1 v_branch_mux (.y(overflow_id), .a(overflow), .b(alu_overflow), .sel(flag_write_enable_ex));

    // Forward ID operands from EX/MEM; the controller gives ready EX priority.
    // Loads need one independent instruction before their result can be used.
    generate
        // Select: 00/11=register file, 01=EX, 10=MEM.
        for (j = 0; j < 64; j++) begin : id_forwarding
            mux4_1 a_mux (.y(forwarded_a_id[j]),
                          .in({read_data1[j], writeback_data[j], result_ex[j], read_data1[j]}),
                          .sel(forward_a_select_id));
            mux4_1 b_mux (.y(forwarded_b_id[j]),
                          .in({read_data2[j], writeback_data[j], result_ex[j], read_data2[j]}),
                          .sel(forward_b_select_id));
        end
    endgenerate

    // CBZ: test forwarded B for zero without using the EX ALU.
    generate
        // OR groups of four bits, then combine the groups.
        for (j = 0; j < 16; j++) begin : id_zero_group
            or #50 group_or (zero_group_id[j], forwarded_b_id[4*j], forwarded_b_id[4*j+1],
                            forwarded_b_id[4*j+2], forwarded_b_id[4*j+3]);
        end
        for (j = 0; j < 4; j++) begin : id_zero_block
            or #50 block_or (zero_block_id[j], zero_group_id[4*j], zero_group_id[4*j+1],
                            zero_group_id[4*j+2], zero_group_id[4*j+3]);
        end
    endgenerate
    // zero_id is 1 only when all 64 bits of forwarded register B are zero.
    nor #50 cbz_zero_detector (zero_id, zero_block_id[0], zero_block_id[1], zero_block_id[2], zero_block_id[3]);

    // ID/EX: save operands and matching controls for EX.
    D_FF id_ex_valid (.q(valid_ex), .d(valid_id), .reset(reset), .clk(clk));
    D_FF id_ex_reg_write (.q(reg_write_ex), .d(reg_write), .reset(reset), .clk(clk));
    D_FF id_ex_flag_write (.q(flag_write_ex), .d(flag_write), .reset(reset), .clk(clk));
    D_FF id_ex_mem_read (.q(mem_read_ex), .d(mem_read), .reset(reset), .clk(clk));
    D_FF id_ex_mem_write (.q(mem_write_ex), .d(mem_write), .reset(reset), .clk(clk));
    D_FF id_ex_alu_source (.q(alu_b_from_reg_ex), .d(alu_b_from_reg), .reset(reset), .clk(clk));
    D_FF id_ex_link (.q(branch_with_link_ex), .d(branch_with_link), .reset(reset), .clk(clk));

    generate
        // Save the forwarded operands, immediate, and PC+4.
        for (i = 0; i < 64; i++) begin : id_ex_data
            D_FF read_data1_bit (.q(read_data1_ex[i]), .d(forwarded_a_id[i]), .reset(reset), .clk(clk));
            // Keep B for STUR's store data.
            D_FF read_data2_bit (.q(read_data2_ex[i]), .d(forwarded_b_id[i]), .reset(reset), .clk(clk));
            D_FF immediate_bit (.q(alu_immediate_ex[i]), .d(alu_immediate[i]), .reset(reset), .clk(clk));
            D_FF pc_plus4_bit (.q(pc_plus4_ex[i]), .d(pc_plus4_id[i]), .reset(reset), .clk(clk));
        end

        // Carry the destination register with its data.
        for (i = 0; i < 5; i++) begin : id_ex_destination
            D_FF destination_bit (.q(write_register_ex[i]), .d(write_register[i]),
                                  .reset(reset), .clk(clk));
        end

        // Save this instruction's ALU control for EX.
        for (i = 0; i < 3; i++) begin : id_ex_alu_control
            D_FF control_bit (.q(alu_control_ex[i]), .d(alu_control[i]), .reset(reset), .clk(clk));
        end
    endgenerate

    // EX: calculate the result while keeping register B for stores.
    generate
        for (j = 0; j < 64; j++) begin : alu_operand
            // ALU B: register for ADDS/SUBS, immediate for ADDI/LDUR/STUR.
            mux2_1 b_mux (.y(alu_b[j]), .a(alu_immediate_ex[j]), .b(read_data2_ex[j]),
                         .sel(alu_b_from_reg_ex));
        end

        for (j = 0; j < 64; j++) begin : ex_result_select
            // Send the ALU result or BL's PC+4 to forwarding and EX/MEM.
            mux2_1 link_mux (.y(result_ex[j]), .a(alu_result[j]),
                            .b(pc_plus4_ex[j]), .sel(branch_with_link_ex));
        end
    endgenerate

    // Run the ALU with the saved EX inputs.
    ALU alu (.A(read_data1_ex), .B(alu_b), .ALUControl(alu_control_ex), .Result(alu_result),
             .Zero(alu_zero), .Negative(alu_negative), .Overflow(alu_overflow), .Carryout(alu_carry));

    // Save NZCV for valid EX flag writes, including ADDS/SUBS to X31.
    // Reset clears saved flags; alu_zero is the live ALU zero result.
    enabled_DFF n_flag (.q(negative), .d(alu_negative), .enable(flag_write_enable_ex), .reset(reset), .clk(clk));
    enabled_DFF z_flag (.q(zero), .d(alu_zero), .enable(flag_write_enable_ex), .reset(reset), .clk(clk));
    enabled_DFF c_flag (.q(carry), .d(alu_carry), .enable(flag_write_enable_ex), .reset(reset), .clk(clk));
    enabled_DFF v_flag (.q(overflow), .d(alu_overflow), .enable(flag_write_enable_ex), .reset(reset), .clk(clk));

    // EX/MEM: save the result, store data, and matching controls for MEM.
    D_FF ex_mem_valid (.q(valid_mem), .d(valid_ex), .reset(reset), .clk(clk));
    D_FF ex_mem_reg_write (.q(reg_write_mem), .d(reg_write_ex), .reset(reset), .clk(clk));
    D_FF ex_mem_mem_read (.q(mem_read_mem), .d(mem_read_ex), .reset(reset), .clk(clk));
    D_FF ex_mem_mem_write (.q(mem_write_mem), .d(mem_write_ex), .reset(reset), .clk(clk));

    generate
        // Save result/address and forwarded store data for MEM.
        for (i = 0; i < 64; i++) begin : ex_mem_data
            D_FF result_bit (.q(result_mem[i]), .d(result_ex[i]), .reset(reset), .clk(clk));
            D_FF store_data_bit (.q(store_data_mem[i]), .d(read_data2_ex[i]), .reset(reset), .clk(clk));
        end

        // Keep the destination aligned with the result as it moves to MEM.
        for (i = 0; i < 5; i++) begin : ex_mem_destination
            D_FF destination_bit (.q(write_register_mem[i]), .d(write_register_ex[i]),
                                  .reset(reset), .clk(clk));
        end
    endgenerate

    // MEM: LDUR reads or STUR writes eight bytes at result_mem.
    // Enables block access during reset or an invalid MEM stage.
    datamem dmem (.address(result_mem), .write_enable(mem_write_enable_mem), .read_enable(mem_read_enable_mem),
                  .write_data(store_data_mem), .clk(clk), .xfer_size(4'd8), .read_data(mem_read_data));

    generate
        // MEM result: loaded data for LDUR; saved ALU/link value otherwise.
        // Feed this value back to ID and forward to MEM/WB.
        for (j = 0; j < 64; j++) begin : writeback_select
            mux2_1 writeback_mux (.y(writeback_data[j]), .a(result_mem[j]), .b(mem_read_data[j]), .sel(mem_read_mem));
        end
    endgenerate

    // MEM/WB: save the result, destination, and write controls for WB.
    D_FF mem_wb_valid (.q(valid_wb), .d(valid_mem), .reset(reset), .clk(clk));
    D_FF mem_wb_reg_write (.q(reg_write_wb), .d(reg_write_mem), .reset(reset), .clk(clk));

    generate
        // Save the writeback value and destination for WB.
        for (i = 0; i < 64; i++) begin : mem_wb_data
            D_FF result_bit (.q(writeback_data_wb[i]), .d(writeback_data[i]), .reset(reset), .clk(clk));
        end

        // Keep the destination and result together through WB.
        for (i = 0; i < 5; i++) begin : mem_wb_destination
            D_FF destination_bit (.q(write_register_wb[i]), .d(write_register_mem[i]),
                                  .reset(reset), .clk(clk));
        end
    endgenerate

    // Shared register file: ID reads; WB writes on rf_clk's rising edge.
    // Writes need valid WB, a write request, and no reset; X31 stays zero.
    regfile rf (.ReadData1(read_data1), .ReadData2(read_data2), .ReadRegister1(source_a_id),
                .ReadRegister2(source_b_id), .WriteRegister(write_register_wb),
                .WriteData(writeback_data_wb), .RegWrite(reg_write_enable_wb), .clk(rf_clk));
endmodule
