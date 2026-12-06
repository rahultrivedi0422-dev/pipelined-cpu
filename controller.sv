`timescale 1ps/1ps

module controller (
    input logic reset,
    input logic [31:0] instruction_id,
    input logic valid_id,
    input logic [4:0] source_a_id, source_b_id,
    input logic valid_ex, reg_write_ex, flag_write_ex, mem_read_ex,
    input logic [4:0] write_register_ex,
    input logic valid_mem, reg_write_mem, mem_read_mem, mem_write_mem,
    input logic [4:0] write_register_mem,
    input logic valid_wb, reg_write_wb,
    input logic negative, overflow, zero_id, // Selected N/V and forwarded-B zero test in ID.
    output logic [2:0] alu_control,
    output logic reg_write, flag_write, mem_read, mem_write,
    output logic reg_write_enable_wb, flag_write_enable_ex,
    output logic mem_read_enable_mem, mem_write_enable_mem,
    output logic branch_taken, branch_with_link, branch_to_register,
    output logic use_imm19, use_mem_offset, read_rd, alu_b_from_reg,
    output logic [1:0] forward_a_select_id, forward_b_select_id
);
    localparam logic [1:0] FORWARD_RF = 2'b00, FORWARD_EX = 2'b01, FORWARD_MEM = 2'b10;

    logic unconditional_branch, branch_on_less, branch_on_zero, active_id;
    logic uses_source_a_id, uses_source_b_id;
    logic match_a_ex, match_b_ex, match_a_mem, match_b_mem;
    logic source_a_pending_id, source_b_pending_id;

    assign active_id = valid_id & ~reset;
    assign reg_write_enable_wb = ~reset & valid_wb & reg_write_wb;
    // Also selects live EX N/V for ID; X31 still updates and forwards flags.
    assign flag_write_enable_ex = ~reset & valid_ex & flag_write_ex;
    assign mem_read_enable_mem = ~reset & valid_mem & mem_read_mem;
    assign mem_write_enable_mem = ~reset & valid_mem & mem_write_mem;
    assign use_imm19 = branch_on_less | branch_on_zero;
    assign use_mem_offset = mem_read | mem_write;
    assign read_rd = branch_on_zero | mem_write | branch_to_register;
    assign branch_taken = active_id & (unconditional_branch | branch_with_link | branch_to_register |
                                       (branch_on_less & (negative ^ overflow)) | (branch_on_zero & zero_id));

    // Compare real ID sources with the captured EX and MEM destinations.
    // X31 is always zero, and invalid or nonwriting instructions cannot produce a value.
    // These are dependency matches, including loads whose result may still be pending.
    assign match_a_ex = active_id & uses_source_a_id & valid_ex & reg_write_ex &
                        (write_register_ex != 5'd31) & (source_a_id == write_register_ex);
    assign match_b_ex = active_id & uses_source_b_id & valid_ex & reg_write_ex &
                        (write_register_ex != 5'd31) & (source_b_id == write_register_ex);
    assign match_a_mem = active_id & uses_source_a_id & valid_mem & reg_write_mem &
                         (write_register_mem != 5'd31) & (source_a_id == write_register_mem);
    assign match_b_mem = active_id & uses_source_b_id & valid_mem & reg_write_mem &
                         (write_register_mem != 5'd31) & (source_b_id == write_register_mem);

    // A matching EX load has only an address; its register value is still pending.
    // Keep the EX match so an older MEM writer cannot supply an obsolete value.
    assign source_a_pending_id = match_a_ex & mem_read_ex;
    assign source_b_pending_id = match_b_ex & mem_read_ex;

    // Select each ID operand independently: 00=RF, 01=EX, 10=MEM.
    // A ready EX result wins over MEM. A pending source blocks both bypasses.
    // RF is the fallback, not a ready load result; software must obey the load slot.
    assign forward_a_select_id = source_a_pending_id ? FORWARD_RF :
                                 match_a_ex ? FORWARD_EX :
                                 match_a_mem ? FORWARD_MEM : FORWARD_RF;
    assign forward_b_select_id = source_b_pending_id ? FORWARD_RF :
                                 match_b_ex ? FORWARD_EX :
                                 match_b_mem ? FORWARD_MEM : FORWARD_RF;

    always_comb begin
        // Unused instruction fields must not create false register dependencies.
        uses_source_a_id = 1'b0;
        uses_source_b_id = 1'b0;
        flag_write = 1'b0;
        alu_b_from_reg = 1'b0;
        alu_control = 3'b010;
        branch_on_zero = 1'b0;
        unconditional_branch = 1'b0;
        branch_with_link = 1'b0;
        branch_to_register = 1'b0;
        mem_read = 1'b0;
        mem_write = 1'b0;

        case (instruction_id[31:22])
            10'b1001000100: begin // ADDI
                reg_write = active_id;
                uses_source_a_id = 1'b1;
            end
            default: reg_write = 1'b0;
        endcase

        case (instruction_id[31:21])
            11'b10101011000: begin // ADDS
                reg_write = active_id;
                flag_write = active_id;
                alu_b_from_reg = 1'b1;
                uses_source_a_id = 1'b1;
                uses_source_b_id = 1'b1;
            end
            11'b11101011000: begin // SUBS
                reg_write = active_id;
                flag_write = active_id;
                alu_b_from_reg = 1'b1;
                alu_control = 3'b011;
                uses_source_a_id = 1'b1;
                uses_source_b_id = 1'b1;
            end
            11'b11010110000: begin // BR
                branch_to_register = 1'b1;
                uses_source_b_id = 1'b1;
            end
        endcase

        case ({instruction_id[31:21], instruction_id[11:10]})
            13'b11111000010_00: begin // LDUR
                reg_write = active_id;
                mem_read = active_id;
                uses_source_a_id = 1'b1;
            end
            13'b11111000000_00: begin // STUR
                mem_write = active_id;
                uses_source_a_id = 1'b1;
                uses_source_b_id = 1'b1;
            end
        endcase

        case (instruction_id[31:26])
            6'b000101: unconditional_branch = 1'b1; // B
            6'b100101: begin // BL
                branch_with_link = 1'b1;
                reg_write = active_id;
            end
        endcase

        case ({instruction_id[31:24], instruction_id[4:0]})
            13'b01010100_01011: branch_on_less = 1'b1; // B.LT
            default: branch_on_less = 1'b0;
        endcase

        case (instruction_id[31:24])
            8'b10110100: begin // CBZ
                // The branch condition uses zero_id; the later EX result is unused.
                branch_on_zero = 1'b1;
                alu_b_from_reg = 1'b1;
                alu_control = 3'b000;
                uses_source_b_id = 1'b1;
            end
        endcase
    end
endmodule
