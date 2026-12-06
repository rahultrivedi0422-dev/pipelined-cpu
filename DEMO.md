# Lab 4 TA demo notes

Start ModelSim in the extracted `lab4` folder. `do runlab.do` runs the default ADDI/B test; X0–X4 should be 0–4. Expand `rf/registers` in the wave window to see all 32 registers, and expand `dmem/mem` for byte-addressed memory.

Before each demo, set the existing active `BENCHMARK` definition in `instructmem.sv` to the filename shown, save it, then run `do runlab.do`. All CPU runs use the existing 1,000-cycle testbench setting.

## 1. Branch delay slot

`BENCHMARK`: `benchmarks/test03_CbzB.arm`.

Final X0–X5 = **1, 0, 4, 1, 31, 0**. HALT/slot PCs alternate **116/120**. X2 counts the writing delay slots.

Show `pc_id`, `pc_if`, `instruction_id`, `branch_taken`, `selected_branch_target`, and `valid_id`. At a taken branch's closing rising edge, the PC loads the target while IF/ID retains the fetched P+4 instruction as a valid slot. There is no flush of that slot.

## 2. Forwarding and flags

`BENCHMARK`: `benchmarks/test10_forwarding.arm`.

Final X0–X10 = **0, 8, 4, 5, 7, 2, -2, -2, 0, 1, -4**. X14–X18 = **5, 8, 9, 1, 99**. Doublewords at byte addresses 0 and 8 are **8 and 5**. NZCV = **1000**. HALT is **236**.

Show `source_a_id`, `source_b_id`, the EX/MEM destination IDs, `result_ex`, `writeback_data`, `forward_a_select_id`, `forward_b_select_id`, and `forwarded_a_id`/`forwarded_b_id`. Select codes are **00 = RF, 01 = EX, 10 = MEM**. A and B are selected separately; the controller gives a ready EX match priority.

For loads, point out the independent instruction before the consumer. For B.LT, show `flag_write_enable_ex`, `alu_negative`, `alu_overflow`, `negative_id`, and `overflow_id`: ID can use the current EX N/V flags before those flags are saved. A flag-writing destination of X31 still updates flags.

## 3. Larger program: Sort

`BENCHMARK`: `benchmarks/test11_Sort.arm`.

Final X11–X20 = **1–10**. The doublewords at byte addresses **0, 8, …, 72** also contain **1–10**. NZCV = **0110**. HALT is **208**. Step 7 first observed HALT at cycle 655, so the default 1,000 cycles includes pipeline drain.

The memory view contains bytes. A stored value of 10 appears as `0a 00 00 00 00 00 00 00` because the supplied model is little-endian.

## Optional: Fibonacci and BL/BR

`BENCHMARK`: `benchmarks/test12_Fibonacci.arm`.

Final X0 = **6**, X1 = **8**, X28 = **8**, X30 = **196**. Doublewords at 0 and 8 are **6 and 196**. NZCV = **0010**. HALT is **196**.

Explain that BL carries **PC+4** to X30 through EX, MEM, and WB. It can forward that link before WB. BR uses forwarded register B as its target. The program saves/restores links on its stack; Step 7 checked 15 calls, 16 returns, 15 link saves/restores, and maximum stack pointer 72.

## Useful transcript commands

```tcl
examine -radix decimal /cpu_tb/dut/data_path/rf/registers
examine -radix hexadecimal /cpu_tb/dut/data_path/dmem/mem
examine /cpu_tb/dut/data_path/negative
examine /cpu_tb/dut/data_path/zero
examine /cpu_tb/dut/data_path/carry
examine /cpu_tb/dut/data_path/overflow
```

Show `clk`, `rf_clk`, and the WB enable/destination/value to explain register-file timing. PC, pipeline registers, and saved flags update on rising `clk`; the register file writes 50 ps after falling `clk`. ID reads settle before the next ID/EX capture.

Before submission, upload the verified ZIP to the Canvas assignment. If working with a partner, follow Lab 1's assignment-group instructions and submit once as a group. Attend the required live TA demo.
