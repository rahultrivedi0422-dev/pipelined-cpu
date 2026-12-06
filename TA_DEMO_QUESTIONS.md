# Lab 4: TA demo practice questions

These are practice questions based on your CPU and the lab requirements. They are not a list supplied by the TA. Answers follow this course's instruction encodings and timing rules.

Start with the questions marked **★**. Practise answering aloud, then point to the matching code or waveform. The trace exercises near the end check whether you can apply the answers.

## Quick reference

| Feature | This implementation |
| --- | --- |
| Pipeline | IF → ID → EX → MEM → WB |
| Pipeline registers | Capture on rising `clk` |
| Register-file reads | Combinational |
| Register-file writes | On rising `rf_clk`, 50 ps after falling `clk` |
| Operand forwarding | EX and MEM results feed muxes in ID, before ID/EX |
| Forwarding priority | Ready EX match before MEM match |
| Load dependency | One independent instruction or no-op before the first consumer |
| Branch decision | In ID, with one executed delay slot |
| B.LT condition | Selected N XOR selected V |
| CBZ condition | Separate zero detector on forwarded register B in ID |
| BL link | Branch PC+4, destination X30 |
| BR register field | Rd, bits [4:0], for this course's encoding |
| Data transfer | Eight bytes, little-endian |
| Default simulation | 40 ns clock, reset through two rising edges, 1,000 active cycles |

## A. Overall design

### 1. ★ What happens in each of the five stages?

**Answer:** IF fetches the instruction. ID decodes it, reads registers, selects forwarded operands, and resolves branches. EX runs the ALU. MEM performs a load/store or passes an ALU/link result along. WB writes a register result.

**Show:** `pc_if`, `instruction_id`, `read_data1_ex`, `result_mem`, and `writeback_data_wb`.

### 2. ★ What changed from the single-cycle CPU?

**Answer:** Different instructions now occupy the stages simultaneously. Pipeline registers separate their data and controls. Forwarding handles register dependencies, the opposite-phase register-file write handles WB-to-ID timing, and the course's scheduled load and branch slots handle the remaining timing requirements.

### 3. Why split the CPU into a wrapper, datapath, and controller?

**Answer:** `cpu.sv` connects the modules. `datapath.sv` contains storage, arithmetic, muxes, memories, and the register file. `controller.sv` decodes ID, checks dependencies, selects forwarding, resolves the branch condition, and qualifies stage enables. The controller is combinational; the pipeline's data and control flip-flops are in the datapath.

### 4. ★ What is saved at each pipeline boundary?

| Boundary | Saved information |
| --- | --- |
| IF/ID | Instruction, its PC, its PC+4, and valid bit |
| ID/EX | Forwarded A/B operands, immediate, destination, PC+4, ALU control, operand/link selection, valid bit, and register/flag/memory requests |
| EX/MEM | ALU/link result, store data, destination, valid bit, and register/memory requests |
| MEM/WB | Selected final result, destination, valid bit, and register-write request |

**Follow-up:** Flag writes are used in EX. They do not need to travel to WB.

### 5. Why must the controls and destination travel with the data?

**Answer:** ID is decoding a different instruction by the time an older instruction reaches EX, MEM, or WB. Using current ID controls would mix instructions. Capturing controls and the destination keeps each result attached to its own operation and register number.

### 6. Do ALU instructions skip MEM? Do stores write a register in WB?

**Answer:** ALU instructions still pass through MEM; their result is carried forward without accessing memory. Stores also advance through the pipeline, but their memory write happens in MEM and their register-write request is zero.

### 7. ★ What does a valid bit mean?

**Answer:** It marks whether a stage contains a real instruction. Reset clears it, making the stage empty. The controller combines validity, the stage's request, and inactive reset before permitting an architectural write or memory access.

An invalid stage can contain changing internal values without being allowed to affect the processor's state.

## B. Clocking and reset

### 8. ★ Why does the register file use the opposite clock phase?

**Answer:** WB can update a register during an ID cycle, and ID can read that new value before the next rising edge captures it into ID/EX. This handles a producer in WB while its consumer is in ID.

**Show:** CPU falling edge → `rf_clk` rising edge → updated read value → next rising-edge ID/EX capture.

### 9. Are register-file reads triggered by the rising edge?

**Answer:** No. Reads are combinational. Changing a read address or a stored register value changes the read output after the mux delay. Writes occur on rising `rf_clk`, which is 50 ps after falling CPU `clk` because of `not #50`.

### 10. ★ What happens with a producer, two independent instructions, then a consumer?

```text
ADDI X1, X31, #5
ADDI X8, X31, #8
ADDI X9, X31, #9
ADDI X2, X1,  #1
```

**Answer:** When the consumer is in ID, the producer is in WB. The falling-phase write makes X1=5 visible to the register-file read. The consumer captures 5 at the next rising edge and eventually writes X2=6. This path uses the register file rather than a dedicated WB forwarding mux.

### 11. ★ What does reset clear, and what does it preserve?

**Answer:** PC, pipeline registers, and saved flags reset on rising `clk`. Clearing the valid bits empties the pipeline. X0–X30 in the reused register file are not reset; they start unknown until written and retain their values across a later reset. X31 is always zero. The data-memory model has no reset input.

### 12. Why also include reset in write enables if valid bits reset?

**Answer:** Reset might be asserted before the next rising edge clears validity. Including `~reset` in the enables blocks side effects during that interval, including a falling-phase register-file write.

For example, `reg_write_enable_wb = ~reset & valid_wb & reg_write_wb`.

## C. Register selection and forwarding

### 13. Which registers does each instruction actually read?

| Instruction | Source A | Source B |
| --- | --- | --- |
| ADDI | Rn | Unused |
| ADDS, SUBS | Rn | Rm |
| LDUR | Rn, the address base | Unused |
| STUR | Rn, the address base | Rd, the value to store |
| CBZ | Unused | Rd, the tested register |
| BR | Unused | Rd, the target register |
| B, BL, B.LT | Unused | Unused; B.LT uses flags |

Rn is [9:5], Rm is [20:16], and Rd is [4:0]. `read_register2_select` chooses Rm or Rd for the second read port.

### 14. ★ Where are the forwarding muxes, and what feeds them?

**Answer:** Both muxes are in ID, before ID/EX. Each chooses its raw register-file read, current EX `result_ex`, or current MEM `writeback_data`. Their selected values are `forwarded_a_id` and `forwarded_b_id`.

These values feed ID/EX. Forwarded B also supplies CBZ's zero test and BR's target.

### 15. ★ Why does EX win when EX and MEM both match?

**Answer:** The EX instruction is newer than the MEM instruction. If both write the register needed by ID, EX holds the most recent preceding value. Selecting MEM would use an outdated result.

```text
ADDI X1, X31, #5
ADDI X1, X31, #9
ADDI X2, X1,  #1
```

When the third instruction is in ID, EX supplies 9 and MEM supplies 5. X2 must become 10.

### 16. What conditions make a forwarding match valid?

**Answer:** The consumer must be valid and actually use that source. The producer must be valid, request a register write, and have a destination other than X31. Its destination must equal the consumer's source number. EX readiness is then checked so a load address is not forwarded as loaded data.

**Show:** `match_a_ex`, `match_b_ex`, `match_a_mem`, and `match_b_mem` in the controller.

### 17. Why have source-use bits?

**Answer:** Some instruction fields are immediates or otherwise unused as register sources. Comparing every field as though it were a register would create false dependencies. For example, ADDI uses only source A, and B uses neither register source.

### 18. Can A and B come from different forwarding stages?

**Answer:** Yes. Each operand has its own comparisons and select signal. A can come from MEM while B comes from EX. This matters for arithmetic with two dependent inputs and for stores with a dependent base and store value.

| Select | Input |
| --- | --- |
| `00` | Register file |
| `01` | EX result |
| `10` | MEM result |
| `11` | Register-file fallback; normal controller choices use the first three codes |

### 19. ★ Why exclude X31 as a forwarding destination?

**Answer:** Reads of X31 must return zero. Forwarding the calculated result of an instruction whose destination is X31 would incorrectly replace that zero. The register file also discards writes to X31.

### 20. Can `SUBS X31, ...` update flags? Can `LDUR X31, ...` read memory?

**Answer:** Yes. Ignoring a register write to X31 must not discard other effects. SUBS still updates NZCV in EX, and LDUR still performs its qualified memory read in MEM. Register forwarding excludes X31 independently of those effects.

### 21. ★ Why does a load need an independent instruction before its consumer?

**Answer:** A load produces an address in EX. Its loaded value is available in MEM. With consecutive load/consumer instructions, the consumer is already in ID while the load is still in EX. One independent instruction moves the consumer's ID cycle to the load's MEM cycle, where MEM-to-ID forwarding can supply the value.

```text
LDUR X1, [X0, #0]
ADDI X8, X31, #8       // independent instruction
ADDI X2, X1, #1        // uses the loaded value through MEM forwarding
```

### 22. ★ Does the EX-load guard stall the CPU?

**Answer:** No. A matching EX load sets `source_a_pending_id` or `source_b_pending_id`. The controller blocks both bypasses for that source and selects the RF fallback. It does not freeze PC or pipeline registers, and it does not make the load data ready early. The program must obey the load scheduling rule.

An immediate consumer can therefore use an old or unknown RF value and produce an incorrect result. The guard alone does not make that sequence supported.

### 23. Why block an older MEM result when a newer EX load matches?

**Answer:** The consumer needs the newer load's value. The older MEM result has been superseded, even though it is ready. Choosing it would silently use stale data. The pending-source guard preserves this priority while software provides the required load slot.

## D. Memory and writeback

### 24. ★ How are a store's address and data handled separately?

**Answer:** ID forwards both register operands. In EX, the ALU adds the base in A to the signed immediate to form the address. The saved B operand remains separate as the store value. EX/MEM captures the address and B value for the memory write.

**Show:** `forwarded_b_id` → `read_data2_ex` → `store_data_mem`. The address goes through `alu_b`, `result_ex`, and `result_mem`.

### 25. When do loads and stores access data memory?

**Answer:** In MEM, using the EX/MEM-captured address and controls. The supplied model reads combinationally when enabled and writes on rising `clk` when enabled. Each access transfers eight bytes through `xfer_size = 4'd8`.

### 26. What is the difference between `writeback_data` and `writeback_data_wb`?

**Answer:** `writeback_data` is the selected MEM-stage result: loaded data for LDUR, or the saved ALU/link value otherwise. It feeds MEM-to-ID forwarding and MEM/WB. `writeback_data_wb` is the registered copy used by the register-file write port in WB.

### 27. Why do memory addresses advance by eight, and how are bytes stored?

**Answer:** A 64-bit value occupies eight bytes. This CPU's accesses must be eight-byte aligned. The supplied memory is little-endian, so the least-significant byte is stored at the lowest address. The 1,024-byte model supports aligned eight-byte accesses through address 1016.

For a stored value of 10, the bytes are `0a 00 00 00 00 00 00 00`.

## E. Branches and delay slots

### 28. ★ Where are branches resolved, and why use a separate branch adder?

**Answer:** Branches resolve in ID. The separate `branch_adder` calculates `pc_id + branch_offset` while the main ALU handles an older instruction in EX. The ID branch decision selects the next PC.

### 29. Why use `pc_id` as the relative branch base?

**Answer:** The offset belongs to the branch instruction in ID. `pc_if` belongs to a different instruction being fetched. Using the fetch PC would calculate the target from the wrong address.

B/BL use the signed 26-bit offset. B.LT/CBZ use the signed 19-bit offset. Appending two zero bits multiplies the instruction offset by four to make a byte offset.

### 30. ★ What exactly happens when a branch is taken?

**Answer:** While the branch at P is in ID, IF fetches P+4. At the closing rising edge, PC captures the target and IF/ID captures P+4 as a valid delay-slot instruction. In the next cycle, ID processes the slot while IF fetches the target.

| Cycle | ID | IF | Closing-edge action |
| --- | --- | --- | --- |
| k | Taken branch at P | P+4 slot | Load target PC and retain the valid slot |
| k+1 | P+4 slot | Target | Advance the slot and capture the target instruction |
| k+2 | Target instruction | Target+4 | Continue |

### 31. Does the delay slot execute when a branch is untaken?

**Answer:** Yes. The slot executes on either outcome. An untaken branch simply keeps the sequential fetch path. The instruction at P+8 executes if control flow reaches it; a taken branch past P+8 bypasses it on that occurrence.

### 32. ★ How does CBZ test its operand while EX uses the ALU?

**Answer:** CBZ uses the separate ID zero detector on `forwarded_b_id`. Sixteen four-input OR gates reduce the 64 bits, four more OR gates combine those results, and a final NOR produces `zero_id`. The EX ALU remains available for the older instruction.

`zero_id` is the CBZ condition. `alu_zero` is the live EX ALU result's zero indication; `zero` is the saved Z flag.

### 33. How does BR get its target?

**Answer:** This course's BR encoding selects Rd, bits [4:0], through register-file port B. The forwarded B value becomes `selected_branch_target`. It can use a preceding ALU result, or a loaded target after the required independent instruction.

### 34. ★ What value does BL write, and when is it available?

**Answer:** BL writes its own PC+4 to X30, following this lab's convention. The destination and PC+4 travel through the pipeline. In EX, the link mux chooses the saved PC+4 as `result_ex`, so it can be forwarded before the X30 write occurs in WB. MEM can forward the link too.

### 35. Why can returning from BL execute the original slot again?

**Answer:** The slot first executes as P+4 immediately after BL. The saved link is also P+4. A later BR to that link reaches the instruction again through normal control flow. These are separate executions; the branch-slot mechanism still executes one slot per branch occurrence.

A branch in another branch's slot is outside the documented scheduled cases used for this lab's validation.

## F. Flags

### 36. What do N, Z, C, and V mean?

| Flag | Meaning |
| --- | --- |
| N | Result bit 63, indicating a negative two's-complement result |
| Z | All result bits are zero |
| C | Arithmetic carry-out; for subtraction, 1 means no unsigned borrow |
| V | Signed arithmetic overflow |

Carry and signed overflow describe different things. An unsigned carry does not by itself mean signed overflow.

### 37. When do saved flags update?

**Answer:** On rising `clk`, for a valid EX ADDS/SUBS with reset inactive. `enabled_DFF` holds the previous flag when its enable is zero; reset clears the flags. Other instructions can change the ALU's live outputs without updating saved NZCV.

### 38. ★ Why does B.LT use N XOR V?

**Answer:** After a signed subtraction, the sign bit alone can be misleading if overflow occurred. N XOR V gives the signed less-than condition. The controller uses the selected ID N/V values for this decision.

### 39. ★ Why forward flags from EX to ID?

**Answer:** A SUBS immediately before B.LT is in EX while B.LT is in ID. Its new flags have not yet been stored in the flag registers. The N/V muxes use current EX outputs when `flag_write_enable_ex` is true; otherwise, they use saved N/V.

**Show:** `alu_negative`/`alu_overflow` → `negative_id`/`overflow_id` → controller branch decision. The CPU wrapper connects these selected ID flags to the controller's `negative` and `overflow` inputs.

### 40. Is flag forwarding disabled when the EX destination is X31?

**Answer:** No. `flag_write_enable_ex` depends on reset, EX validity, and the flag-write request. It does not depend on the destination register. SUBS to X31 must still update flags and supply them to an adjacent B.LT.

## G. Hazards, performance, and structural design

### 41. ★ How does this CPU handle the three hazard types?

| Hazard | Handling in this CPU |
| --- | --- |
| Structural | Separate instruction/data memories; separate PC incrementer, branch adder, and EX ALU; all register writes use WB |
| Data | Independent ID operand forwarding, EX priority, flag forwarding, falling-phase RF writes, and software-scheduled load consumers |
| Control | Resolve branches in ID and execute one delay slot |

### 42. Does pipelining make every instruction finish five times faster?

**Answer:** No. An instruction still passes through five stages. Pipelining overlaps different instructions to improve throughput. Ideally, after filling, the pipeline can advance one instruction per cycle. Scheduled no-ops reduce useful work per cycle, and actual speedup depends on stage timing and overhead.

### 43. Why use a 40 ns clock? Is that the maximum hardware frequency?

**Answer:** The validation used a 40 ns period and observed positive capture margin on the tested paths. The smallest observed margin was 19.25 ns on the falling-phase RF path. A 40 ns simulation clock is 25 MHz, but these measurements are not a static timing bound or proof of maximum hardware frequency. The supplied memory model has no read access delay.

### 44. Why use explicit muxes, adders, and flip-flops?

**Answer:** The course requires a mostly structural processor. The datapath uses the existing structural components, gate delays, and supplied D_FF cells. Generate loops repeat bit-level hardware. Instruction decode and forwarding decisions are combinational RTL in the controller.

## H. Running, demonstrating, and debugging

### 45. ★ How do you run a different benchmark with the original launcher?

**Answer:** Change the filename in the existing active `BENCHMARK` definition in `instructmem.sv`, save, and run `do runlab.do` in the ModelSim GUI from the project folder. Keep one active definition and a relative path such as `benchmarks/test03_CbzB.arm`.

The restored original launcher accepts an optional module name. It does not accept benchmark or cycle-count arguments. CPU runs use the existing 1,000-cycle testbench setting.

### 46. Does reaching a repeated PC prove the program passed?

**Answer:** No. An error self-loop can repeat too. Check the intended HALT address and final register/memory values. Because HALT is a self-branch with a slot, its PC and P+4 slot alternate in ID. The testbench eventually stops the simulation; the CPU has no separate hardware HALT instruction here.

### 47. If a register has the wrong value, what do you check first?

**Answer:** Trace the instruction's destination, valid bit, and write request through the stages. Then check `writeback_data_wb`, `write_register_wb`, `reg_write_enable_wb`, and the rising `rf_clk` write. If WB received the wrong value, work backward through MEM selection, the EX ALU, and the ID forwarding choices.

For a store, trace its MEM write instead of expecting a register write. For a flag error, trace its qualified EX update.

### 48. Why might some registers or memory locations show X?

**Answer:** Unwritten X0–X30 and uninitialized data-memory bytes are unknown in these reused models. Only values initialized by the program should be expected to be known. An X in a value that should have been produced suggests a missing dependency path, an unsupported load schedule, or a control/data alignment error.

### 49. Is `ADDI X31, X31, #0` a useful no-op?

**Answer:** Yes. It has no architectural effect because the X31 write is discarded and ADDI does not update flags or memory. It may still carry a valid bit and register-write request through the pipeline. That differs from an invalid stage, which has no valid instruction.

### 50. What results show that the larger programs worked?

**Answer:** Sort leaves X11–X20 and ten doublewords in ascending order, 1–10. Fibonacci leaves X1=8 for its supplied input 6, restores X0=6, and finishes with X28=8 and X30=196. Step 7 also checked its 15 calls, 16 returns, 15 link saves/restores, and maximum stack pointer 72.

These final results support the expected behavior; the directed tests and wave traces provide evidence for individual forwarding, flag, reset, and branch paths.

## Trace exercises

Try each question before reading its answer.

### Exercise 1: Follow two dependent ADDIs

```text
I1: ADDI X1, X31, #5
I2: ADDI X2, X1,  #1
```

**Question:** When does I2 receive 5? When does X1 get its register-file write?

| Illustrative cycle | IF | ID | EX | MEM | WB |
| --- | --- | --- | --- | --- | --- |
| 1 | I1 | — | — | — | — |
| 2 | I2 | I1 | — | — | — |
| 3 | Next | I2 | I1 | — | — |
| 4 | … | Next | I2 | I1 | — |
| 5 | … | … | Next | I2 | I1 |
| 6 | … | … | … | Next | I2 |

**Answer:** During cycle 3, I2 selects I1's current EX result, 5, and captures it into ID/EX at the closing rising edge. I1 writes X1 on the falling phase of its WB cycle, cycle 5. I2 later writes X2=6. The cycle labels start with the first IF interval, rather than the benchmark results report's completion counter.

### Exercise 2: Forward both store operands

```text
ADDI X5, X31, #16
ADDI X6, X31, #77
STUR X6, [X5, #8]
```

**Question:** Where does each store operand come from? What is written where?

**Answer:** While STUR is in ID, X5's producer is in MEM and X6's producer is in EX. Select A=`10` and B=`01`. EX computes address 16+8=24 while preserving store data 77. MEM writes the 64-bit value 77 to bytes 24–31. The first byte is `4d`; the other seven are zero.

### Exercise 3: Explain the pending-load case

Assume X0 already holds a valid memory address.

```text
ADDI X1, X31, #5
LDUR X1, [X0, #0]
ADDI X2, X1, #1
```

**Question:** Can the third instruction use the ready value 5 from MEM?

**Answer:** No. The newer EX load also targets X1, so 5 is stale. The load guard marks A pending and blocks that MEM bypass. This sequence also violates the load scheduling rule; the CPU does not insert a stall. Put an independent instruction or no-op between LDUR and the consumer.

### Exercise 4: Trace a taken branch with a writing slot

```text
0:  B target
4:  ADDI X1, X31, #7
8:  ADDI X2, X31, #9
12: target: ADDI X3, X31, #11
```

**Question:** Which register writes happen on this path?

**Answer:** The slot at 4 writes X1=7. The branch targets 12, where X3 becomes 11. The instruction at 8 is bypassed, so X2 keeps its previous value; it may remain unknown if never initialized. Do not assume X2 becomes zero.

**Follow-up:** For a relative branch at byte 100 targeting byte 84, the byte displacement is -16 and the encoded instruction offset is -4.

### Exercise 5: Compute flags and the B.LT decision

**Case A:** ADDS computes `0x7fffffffffffffff + 1`.

**Answer:** Result=`0x8000000000000000`, NZCV=`1001`. N=1 and V=1, so N XOR V=0 and B.LT is untaken. A negative-looking result alone is insufficient.

**Case B:** SUBS computes `0 - 1`, with destination X31.

**Answer:** The arithmetic result is all ones; NZCV=`1000`. The register result is discarded, but the flags still update. An immediately following B.LT uses the live EX N/V and is taken.

### Exercise 6: Trace a BL link

Assume BL is at byte 100 and targets byte 200; its writing slot is at 104.

**Question:** What value reaches X30? Can the slot read it before WB?

**Answer:** The link is 104. The slot is in ID while BL is in EX, so a dependency on X30 selects EX's link value. The first target instruction can select that same link from MEM. X30 is updated later in WB. A subsequent BR X30 targets 104, so execution can return to the original slot address.

## Benchmark result sheet

All nine supplied programs passed the Step 7 assertion suite. This table is a reference for the supplied programs, not a prediction of which program the TA will choose.

| Program | HALT byte PC | Main expected results |
| --- | ---: | --- |
| test01_AddiB | 20 | X0–X4 = 0–4 |
| test02_AddsSubs | 36 | X0–X7 = 1, -1, 2, -3, -2, -5, 0, -6; NZCV=1010 |
| test03_CbzB | 116 | X0–X5 = 1, 0, 4, 1, 31, 0; X2 counts writing slots |
| test04_LdurStur | 44 | X0–X7 = 1, 2, 3, 8, 11, 1, 2, 3; doublewords at 0/8/16 = 1/2/3 |
| test05_Blt | 56 | X0=X1=1; NZCV=1000 |
| test06_BlBr | 76 | X0–X5 = 1, 0, 0, 1, 52, 64; X29=20; X30=68 |
| test10_forwarding | 236 | X0–X10 = 0, 8, 4, 5, 7, 2, -2, -2, 0, 1, -4; X14–X18 = 5, 8, 9, 1, 99; doublewords 0/8 = 8/5 |
| test11_Sort | 208 | X11–X20 = 1–10; doublewords at 0, 8, …, 72 = 1–10 |
| test12_Fibonacci | 196 | X0=6; X1=8; X28=8; X30=196; doublewords 0/8 = 6/196 |

X31 must be zero in every case. A HALT at P has its slot at P+4.

## Code and waveform lookup

The full datapath path in the current testbench is `/cpu_tb/dut/data_path/`. The controller path is `/cpu_tb/dut/control/`.

| What to explain | Where to look |
| --- | --- |
| Module connections and selected ID flags | `cpu.sv`: `data_path` and `control` |
| Clock inversion | `datapath.sv`: `register_clock_inverter` |
| IF/ID storage | `if_id_valid`, `if_id_pc`, `if_id_instruction` |
| Source register selection | `read_register2_select`; controller `uses_source_a_id`, `uses_source_b_id` |
| Match conditions and EX priority | `controller.sv`: `match_*`, `source_*_pending_id`, `forward_*_select_id` |
| Operand forwarding muxes | `datapath.sv`: `id_forwarding`; observe `forwarded_a_id`, `forwarded_b_id` |
| Branch address and target selection | `branch_adder`, `branch_select`, `selected_branch_target`, `branch_taken` |
| CBZ detector | `id_zero_group`, `id_zero_block`, `cbz_zero_detector`, `zero_id` |
| Flag forwarding | `n_branch_mux`, `v_branch_mux`, `negative_id`, `overflow_id` |
| ID/EX controls and data | `id_ex_*`, `read_data1_ex`, `read_data2_ex`, `alu_control_ex` |
| EX result and BL link | `alu`, `ex_result_select`, `result_ex`, `pc_plus4_ex` |
| Saved flags | `n_flag`, `z_flag`, `c_flag`, `v_flag`; `flag_write_enable_ex` |
| Store path | `read_data2_ex`, `ex_mem_data`, `store_data_mem`, `result_mem`, `mem_write_enable_mem` |
| Load and MEM result selection | `dmem`, `mem_read_data`, `writeback_select`, `writeback_data` |
| Final WB write | `writeback_data_wb`, `write_register_wb`, `reg_write_enable_wb`, `rf_clk`, `rf/registers` |

## Answers to avoid

| Inaccurate answer | Correct answer for this CPU |
| --- | --- |
| “The register file reads on the rising edge.” | Reads are combinational; writes use the opposite clock phase. |
| “All hazards are fixed by forwarding.” | Loads also require software scheduling; branches execute a slot. |
| “The EX-load guard stalls.” | It blocks unsuitable bypasses without stopping the pipeline. |
| “A taken branch flushes the next instruction.” | P+4 is retained as the valid delay slot. |
| “B.LT only checks N.” | It checks N XOR V, using live EX flags when appropriate. |
| “CBZ uses the EX ALU's zero flag.” | It uses the separate ID zero detector on forwarded B. |
| “BL saves PC+8 because there is a delay slot.” | This course implementation saves PC+4. |
| “Writing X31 has no other effect.” | The register write is ignored; flags or memory reads can still occur. |
| “All registers start at zero.” | Only X31 is guaranteed zero; X0–X30 are unreset. |
| “writeback_data is already the WB register.” | It is MEM's selected value; `writeback_data_wb` is the registered WB copy. |

## Final practice checklist

- [ ] Explain the five stages and what each pipeline register saves.
- [ ] Trace a dependent ADDI pair and identify the EX forwarding cycle.
- [ ] Explain MEM forwarding and same-cycle WB-to-ID register-file timing.
- [ ] Explain the unsupported immediate load consumer and the pending-load guard.
- [ ] Trace a store's forwarded base and data separately.
- [ ] Trace a taken branch, its valid writing slot, and the target fetch.
- [ ] Explain adjacent SUBS/B.LT and a flag write to X31.
- [ ] Explain the BL link and a forwarded BR target.
- [ ] Run a selected benchmark using the original launcher and show the expected state.
- [ ] Find each relevant signal in the code and ModelSim without relying only on the written answers.
