# Lab 4 CPU Design Rules

Use these requirements and design decisions while implementing [LAB4_PLAN.md](LAB4_PLAN.md).

## Lecture references

Page numbers refer to the PDF viewer. Slide numbers refer to the printed number on each scanned slide.

| Lecture | Location | Design used for Lab 4 |
| --- | --- | --- |
| [Pipelining](../../lecture/s102_Pipelining.PDF) | PDF pages 7-8, slides 107-108 | Five stages with registers between stages. Decode generates controls that advance with the corresponding data. |
| [Pipelining](../../lecture/s102_Pipelining.PDF) | PDF pages 9-15, slides 109-115 | Manage structural, data, and control hazards. ALU instructions pass through MEM and use the register-file write port in stage 5, alongside loads. Stores write data memory in MEM. |
| [Control hazards](../../lecture/s118_ControlHazards.PDF) | PDF pages 2-3, slides 118-119 | Compute the branch target and condition in Reg/Dec and update the PC at the end of that stage. |
| [Control hazards](../../lecture/s118_ControlHazards.PDF) | PDF page 6, slide 122 | Execute the instruction immediately after a branch as its delay slot. |
| [Data hazards](<../../lecture/s123_DataHazards (1).PDF>) | PDF page 3, slide 124 | Invert the register-file clock so a write becomes visible to reads during the same CPU cycle. |
| [Data hazards](<../../lecture/s123_DataHazards (1).PDF>) | PDF pages 4-5, slides 125-126 | Forward the current EX and MEM results into the register operands at the end of Reg/Dec, before ID/EX. |
| [Data hazards](<../../lecture/s123_DataHazards (1).PDF>) | PDF pages 6-7, slides 127-128 | Schedule an independent instruction or no-op after a load. MEM forwarding supplies later consumers. |

The lab handouts define the ten supported instructions, BL's link value of the branch PC + 4, and the one-slot branch and load contracts. Lecture examples using ADD, AND, ORR, and EOR illustrate pipeline timing. The final lecture arrangement uses accelerated Reg/Dec branches and scheduled delay slots. The initial EX branch example and the stall and prediction examples are intermediate teaching alternatives.

## Course requirements

| Handout | Requirements carried into Lab 4 |
| --- | --- |
| Lab 1 register file | Build a structural datapath using gates with at most four inputs and 50 ps delay per primitive. Build state from the supplied `D_FF` and keep X31 hardwired to zero. RTL and dataflow are allowed for CPU control. Supply ModelSim scripts and wave setup and attend the TA demo. |
| Lab 2 ALU | Preserve the ALU interface, operation codes, and negative, zero, carry, and overflow outputs. |
| Lab 3 CPU | Follow the instruction encodings and semantics, reuse the supplied memories, and provide a CPU testbench and demo signals. The instruction descriptions specify the Lab 4 branch and load delay slots. |
| Lab 4 CPU | Pipeline the same ten instructions with forwarding and one delay slot after each load and branch. Reuse the Lab 3 programs and show the modified registers at the end of execution. |

## Reusable components and coding style

- Use [lab3_final](../lab3/lab3_final/) as the single-cycle reference for decode, wiring, interfaces, and benchmark programs.
- Reuse `D_FF.sv`, `enabled_DFF.sv`, `register64.sv`, `regfile.sv`, `decoder5_32.sv`, `mux2_1.sv`, `mux4_1.sv`, `mux32_1.sv`, `mux64_32_1.sv`, `OneBitAdder.sv`, `Adder64Bit.sv`, and `ALU.sv`. Keep the existing register file and ALU port names, order, and widths.
- Keep `instructmem.sv`, `datamem.sv`, and the nine benchmarks. Preserve the supplied memory models’ comments, port interfaces, and behavior. Instruction memory reads combinationally. Data memory reads combinationally and writes on the rising edge, with little-endian byte order and alignment and range checks.
- Use structural arithmetic and muxes. Use wiring and constants for field extraction and extension. Match Lab 3’s `1ps/1ps` timescale in gate-bearing modules that use `#50`. Keep the supplied memories’ own timescales.
- Instantiate `D_FF` unchanged. Connect PC, pipeline, and flag cells to the original CPU clock and use a mux on D for an enable. At the register-file instance, use the lecture's single clock inversion for the Lab 4 clocking exception. Use generate loops for repeated bit cells and named-port connections in new modules.
- Use stage suffixes such as `pc_if`, `instruction_id`, `alu_result_ex`, and `writeback_data_wb`. Keep names visible in ModelSim. Match the compact instance layout and short timing comments in the Lab 3 CPU.
- Test CPU wiring through `cpu_tb.sv`. If the register file, ALU, or a helper they use changes, rerun the affected component test. Use `regstim_tb.sv` for register reads, writes, and X31 and `alustim_tb.sv` for ALU results and flags.

## Datapath and controller

| Module | Responsibility |
| --- | --- |
| `cpu.sv` | Preserve `cpu(clk, reset)` and connect the datapath and controller. |
| `datapath.sv` | Hold the PC, pipeline registers, saved flags, and register file. Instantiate the memories, EX ALU, IF PC incrementer, ID branch adder and zero detector, operand and flag muxes, and register-file clock inverter. Keep `imem`, `rf`, `alu`, and `dmem` as instance names. |
| `controller.sv` | Decode the ID instruction, compare ID sources with EX and MEM destinations, select forwarded operands and flags, resolve the ID branch condition, and qualify stage-specific enables. |

The datapath exposes the ID instruction and source IDs, EX and MEM destination IDs, valid bits, pipelined write requests, the EX load indication, the EX flag-write request, and WB metadata as needed. It also supplies the ID zero-test result and selected ID N and V flags. The controller returns ID decode controls, two forwarding selects, the ID branch decision, and enables for EX flag updates, MEM accesses, and WB register writes. The qualified EX flag-write enable also serves as the flag-forward select.

Reg/Dec generates the ALU control and operand select for use one cycle later, memory controls for use two cycles later, and the register-write request for use three cycles later. Branch selection and register read selection take effect in ID. Pipeline storage for all control bits uses the supplied flip-flop cells.

| Pipeline boundary | Data and control to carry |
| --- | --- |
| IF/ID | Valid, instruction, its PC, and its PC + 4. |
| ID/EX | Valid, the two register operands after ID forwarding, immediate, destination ID, instruction PC or PC + 4 where needed, ALU control and register/immediate select, link-result select, register and flag write requests, and memory controls. Relative branch targets and conditions are used in ID. |
| EX/MEM | Valid, destination ID, ALU result or link value, forwarded store data, register and memory requests, and load-result selection. The ALU result is the address for LDUR and STUR. |
| MEM/WB | Valid, destination ID, register write request, and final ALU, link, or memory result. |

Clear the PC, saved flags, and pipeline valid bits synchronously on reset. Qualify EX flag updates, MEM memory requests, and WB register writes with the corresponding valid bit and inactive reset. The reused register file keeps X0–X30 across reset, and those registers start unknown until written. The supplied data memory starts unknown and has no reset input.

## Structural hazards and clock timing

Every instruction advances through IF, ID, EX, MEM, and WB. Instructions use their relevant units at the same stage. All register-writing instructions, including ALU operations and BL, use the single register-file write port in WB. The MEM stage carries an ALU or link result forward when data memory is unused. A store writes memory in MEM and has no register write in WB.

Instruction memory serves IF and data memory serves MEM independently. The IF PC incrementer, ID branch-target adder, and EX ALU are separate units. ID uses the register file's two read ports while WB uses its write port.

PC, pipeline, and saved-flag state update on the CPU rising edge. A single `not #50` gate in a `1ps/1ps` module produces `rf_clk`. The reused register file writes on `posedge rf_clk`, shortly after the CPU falling edge. This implements the same-cycle write/read behavior shown on slide 124. WB data and address must settle before that write, and the register-file reads must settle before the next rising-edge ID/EX capture. Check these half-cycle paths with the actual gate delays.

## Data hazards and forwarding in Decode

Both forwarding muxes sit at the end of ID. They select register-file data, `result_ex`, or the selected MEM result `writeback_data`. The selected register operands feed ID branch logic and are captured in ID/EX for later ALU and store use. `result_mem` is the EX/MEM-captured ALU/link result and supplies the address for loads; load forwarding uses the memory-selected `writeback_data` instead.

| Producer position while the consumer is in ID | Value supplied to the consumer |
| --- | --- |
| EX with a ready matching ALU or BL result | Current `result_ex`, including the ALU-or-link selection, before EX/MEM. |
| MEM with a matching destination and no newer EX match | Current `writeback_data`, after ALU/link-or-load selection and before MEM/WB. |
| WB | Register-file read after the falling-phase WB write, before the rising-edge ID/EX capture. |
| Already completed WB | Register-file read. |

Compare each real ID source with the EX and MEM destination independently. Require valid consumer and producer stages, the producer's register-write request, and a destination other than X31. Prefer the newer EX match. A matching EX load has a pending value and blocks an older MEM match from winning. Its ALU address is unsuitable as loaded data. `source_a_pending_id` and `source_b_pending_id` mark these dependencies; a pending operand selects the RF fallback with both bypasses blocked. This guard does not insert a stall or supply the load value early. The supported load schedule places an independent instruction or no-op between LDUR and its first consumer, so that consumer reaches ID when the load is in MEM.

ID forwarding also supplies STUR's data and base address, BR's target, and CBZ's tested value. Keep the register B operand separately from the immediate used by the EX address calculation.

## Control hazards and flags in Decode

Compute relative branch targets from `pc_id` with the signed shifted immediate and the dedicated branch adder. BR selects its forwarded ID register operand. CBZ uses a separate structural zero tree on its forwarded operand so the older EX instruction can use the main ALU concurrently.

The ID tree supplies `zero_id` from `forwarded_b_id` through two levels of four-input OR gates and a final four-input NOR. The controller uses `zero_id` for CBZ; the EX ALU's `alu_zero` output still supplies the saved Z flag.

A branch in ID at address P resolves while IF fetches P + 4. At the closing rising edge, capture that IF word as a valid delay-slot instruction and choose the taken target or the sequential fetch address for the PC. The target starts IF in the next cycle. Preserve the slot on both taken and untaken branches. Give reset priority over this sequencing.

An adjacent ADDS/SUBS is in EX while B.LT is in ID. Select the current EX N and V outputs when that instruction has a valid flag-write request. Otherwise select the saved flags, then evaluate N XOR V. Save all four EX flags on the rising edge when qualified. The flag-forward select is independent of the register destination, including X31. This flag bypass is a design consequence of the accelerated branch timing and the lab's B.LT instruction.

BL redirects fetch in ID and carries the branch's PC + 4 and destination X30 down the pipeline. Its selected EX link result participates in forwarding and its register write takes place in WB. Returning to the link address can execute the original delay-slot instruction again. The supplied benchmarks define the expected results for that behavior.

The supplied lecture examples and benchmarks leave a branch in another branch's delay slot unspecified. Use the provided scheduled programs and directed tests for the documented cases.

## Instruction decode reference

| Instruction and Lab 3 opcode | Source A | Source B | Operation and stage |
| --- | --- | --- | --- |
| ADDI `1001000100` ([31:22]) | Rn | — | Add zero-extended Imm12 and write Rd. |
| ADDS `10101011000` ([31:21]) | Rn | Rm | Add, write Rd, and update NZCV. |
| SUBS `11101011000` ([31:21]) | Rn | Rm | Subtract, write Rd, and update NZCV. |
| LDUR `11111000010_00` ({[31:21], [11:10]}) | Rn | — | Add signed Imm9, read 8 bytes in MEM, and write Rd in WB. |
| STUR `11111000000_00` ({[31:21], [11:10]}) | Rn | Rd | Add signed Imm9 and send source B to the MEM write-data input. |
| B `000101` ([31:26]) | — | — | Redirect in ID to instruction PC plus signed Imm26 shifted left two. |
| B.LT `01010100_01011` ({[31:24], [4:0]}) | — | — | Redirect in ID using the signed Imm19 offset when selected N XOR V is set. |
| BL `100101` ([31:26]) | — | — | Redirect in ID as B and write the branch's PC + 4 to X30 in WB. |
| BR `11010110000` ([31:21]) | — | Rd | Redirect in ID to forwarded source B. |
| CBZ `10110100` ([31:24]) | — | Rd | Redirect in ID using the signed Imm19 offset when forwarded source B is zero. |

`Rn = instruction[9:5]`, `Rm = instruction[20:16]`, and `Rd = instruction[4:0]`. Imm12 comes from [21:10], Imm9 from [20:12], Imm19 from [23:5], and Imm26 from [25:0]. Build extensions with concatenation and replicated sign bits. Preserve ALU controls `010` for add, `011` for subtract, and `000` for pass B.
