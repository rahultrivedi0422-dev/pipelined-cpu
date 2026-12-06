# EE469 Lab 4 — Pipelined ARM CPU

This project implements IF, ID, EX, MEM, and WB stages. The datapath is structural; the controller decodes instructions, selects forwarding, resolves branches in ID, and qualifies writes. The CPU supports ADDI, ADDS, SUBS, LDUR, STUR, B, B.LT, BL, BR, and CBZ.

## Run in ModelSim

Extract the ZIP. In ModelSim, change directory to its `lab4` folder, which contains `runlab.do`, then run:

```tcl
do runlab.do
```

This compiles the local SystemVerilog files, creates the work library, loads `cpu_tb` with signal access and 1 ps resolution, applies `cpu_wave.do`, and runs until the testbench stops. The default benchmark is `test01_AddiB.arm`, the clock period is 40 ns, and the run length is 1,000 cycles after two reset rising edges.

The default result is X0–X4 = 0–4, X31 = 0, and alternating HALT/slot PCs 20 and 24. The self-branch continues to loop; the testbench stops the simulation.

## Select a benchmark

Change the filename in the existing active `BENCHMARK` definition near the top of `instructmem.sv`. For example:

```systemverilog
`define BENCHMARK "benchmarks/test03_CbzB.arm"
```

Save the file and run `do runlab.do` again to recompile and load it. Keep one active definition and use a path relative to this folder. Restore `benchmarks/test01_AddiB.arm` in that definition to return to ADDI/B. The original launcher accepts an optional module name, such as `do runlab.do regstim`; it has no benchmark or cycle-count arguments. CPU runs keep the testbench's 1,000-cycle setting.

All nine supplied benchmarks passed the Step 7 assertion suite at 40 ns. See [DEMO.md](DEMO.md) for the demo commands and expected results.

## Design behavior

- Forward EX and MEM values into ID, independently for register sources A and B; a ready EX match wins.
- Leave one independent instruction or no-op between LDUR and its first consumer. There is no automatic load stall.
- Execute one delay slot after a branch, whether taken or untaken. Resolve its target and condition in ID.
- BL writes PC+4 to X30. BR reads the course encoding's Rd field as its target register.
- Pipeline registers update on rising `clk`. The register file writes 50 ps after falling `clk`, allowing a same-cycle ID read before the next capture.
- X31 stays zero. ADDS/SUBS to X31 still update flags.

## Package contents

`cpu.sv` connects `datapath.sv` and `controller.sv`. The other design files supply the ALU, register file, muxes, adders, flip-flops, and memory models. `cpu_tb.sv`, component testbenches, run/wave scripts, and the nine files in `benchmarks/` are included. `MANIFEST.sha256` lists the packaged file hashes.

Generated work libraries, simulator configuration, transcripts, waveform databases, development checkpoints, and validation output are excluded. They are created locally as needed. No external project files are needed to compile or run the CPU.
