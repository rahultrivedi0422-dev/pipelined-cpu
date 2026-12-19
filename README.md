# Pipelined CPU

A 64-bit CPU written in SystemVerilog with a five-stage pipeline and a structural datapath. It implements a subset of ARM instructions and includes a ModelSim testbench, waveform setup, and nine benchmark programs.

## Architecture

| Stage | Work |
| --- | --- |
| IF — Fetch | Read the instruction at the current PC and compute the next sequential address. |
| ID — Decode | Decode controls, read and forward register operands, and resolve branches. |
| EX — Execute | Run the ALU, calculate load and store addresses, and compute condition flags. |
| MEM — Memory | Access data memory and select the value to forward or write back. |
| WB — Writeback | Write the result to the register file on the falling clock phase. |

The CPU supports `ADDI`, `ADDS`, `SUBS`, `LDUR`, `STUR`, `B`, `B.LT`, `BL`, `BR`, and `CBZ`.

- **Data forwarding.** Each Decode operand independently selects a register file, EX, or MEM value. The newest matching producer takes priority. The falling-phase write lets Decode read a result written by WB in the same cycle.
- **Load delay.** The loaded value is available for forwarding from MEM. Programs leave one independent instruction or NOP between `LDUR` and its first consumer.
- **Branch delay.** Decode selects the next PC. The instruction immediately after a branch executes as its delay slot on either branch outcome. `CBZ` checks a forwarded register value, and `B.LT` uses the newest negative and overflow flags.
- **Zero register.** X31 always reads zero. `ADDS` and `SUBS` targeting X31 still update flags.

Open [the pipeline diagram](LAB4_PIPELINE_DIAGRAM.html) locally to explore the datapath and forwarding paths.

## Run in ModelSim

1. Clone or download the repository and open ModelSim.
2. Set ModelSim’s working directory to the folder containing `runlab.do`.
3. Enter this command in the Transcript window.

   ```tcl
   do runlab.do
   ```

The script compiles the SystemVerilog files, starts `cpu_tb`, and loads the waveform layout. The testbench uses a 40 ns clock and runs for 1,000 cycles after reset. The default benchmark, `test01_AddiB.arm`, leaves X0–X4 with values 0–4 and loops between byte addresses 20 and 24.

To run another program, change the active `BENCHMARK` definition in [instructmem.sv](instructmem.sv) and run the same command again.

```systemverilog
`define BENCHMARK "benchmarks/test03_CbzB.arm"
```

The [benchmark suite](benchmarks/) covers arithmetic, branches, loads and stores, forwarding, sorting, and Fibonacci. All nine programs passed the ModelSim checks at a 40 ns clock period. [Demo notes](DEMO.md) list the expected results and signals to watch.

## Project files

| File | Role |
| --- | --- |
| [cpu.sv](cpu.sv) | Connects the datapath and controller. |
| [datapath.sv](datapath.sv) | Implements pipeline registers, operand muxes, branch logic, and memory connections. |
| [controller.sv](controller.sv) | Decodes instructions, selects forwarding, and qualifies write enables. |
| [cpu_tb.sv](cpu_tb.sv) and [cpu_wave.do](cpu_wave.do) | CPU testbench and waveform setup. |
| [benchmarks/](benchmarks/) | Instruction programs loaded by the simulator. |
