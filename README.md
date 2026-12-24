# 8-Bit Pipelined Processor Using VHDL

A basic **8-bit pipelined processor** designed and functionally simulated using **VHDL** in **AMD Vivado 2026.1**.

The processor uses a three-stage pipeline — Instruction Fetch (IF), Instruction Decode (ID), and Execute (EX) — and supports arithmetic and memory-transfer instructions. The design also includes forwarding from the Execute stage to the Decode stage to handle the register dependencies exercised by the demonstration program.

## Project Overview

### Main specifications

| Feature | Implementation |
|---|---|
| Datapath width | 8 bits |
| Instruction width | 16 bits |
| General-purpose registers | 8 (R0–R7) |
| Instruction memory | 256 × 16-bit words |
| Data memory | 128 × 8-bit locations |
| Pipeline stages | IF → ID → EX |
| Memory access and write-back | Included in EX |
| Supported instructions | ADD, SUB, LOAD, STORE, NOP |
| HDL | VHDL |
| Design and simulation tool | AMD Vivado 2026.1 |
| Testbench clock | 10 ns period (100 MHz) |

## Repository Contents

The repository contains the following seven design modules and testbench:

| File | Purpose |
|---|---|
| `alu.vhd` | 8-bit arithmetic unit for addition and subtraction; generates a zero flag. |
| `control_unit.vhd` | Decodes the opcode and generates register-write, memory-write, memory-to-register, and ALU-subtract control signals. |
| `reg_file.vhd` | Implements eight 8-bit registers, two asynchronous read ports, and one synchronous write port. |
| `instr_mem.vhd` | Implements the 256 × 16-bit instruction ROM and the demonstration program. |
| `data_mem.vhd` | Implements 128 × 8-bit data RAM with asynchronous read and synchronous write. |
| `cpu_pipeline.vhd` | Integrates the processor modules, pipeline registers, forwarding logic, and write-back selection. |
| `tb_cpu.vhd` | Testbench that generates the clock and reset and reports register write-back events. |

Simulation evidence:

- `simulation_success.png` — simulator console showing register write-back messages.
- `simulation_waveform.png` — waveform showing processor signals and data-memory contents.

## Processor Architecture

The processor operates through three stages:

1. **Instruction Fetch (IF):** The program counter selects a 16-bit instruction from instruction ROM.
2. **Instruction Decode (ID):** The opcode is decoded, register operands are read, and forwarding selects a recent result when a source-register dependency is detected.
3. **Execute (EX):** The ALU performs ADD or SUB, or the data memory performs a LOAD/STORE operation. Register write-back is also performed in this stage.

The pipeline uses an IF/ID instruction register and an ID/EX register for control and operand information. The design uses separate instruction and data memories.

## Instruction Set

| Instruction | Opcode | Operation |
|---|---|---|
| NOP | `000` | No operation |
| ADD | `001` | `R[rd] = R[rs] + R[rt]` |
| SUB | `010` | `R[rd] = R[rs] - R[rt]` |
| LOAD | `011` | `R[rd] = RAM[address]` |
| STORE | `100` | `RAM[address] = R[rs]` |

Arithmetic results are 8 bits wide. Therefore, results wrap around modulo 256. For example, `3 - 10` is represented as `249` (`0xF9`) in unsigned 8-bit form.

## Demonstration Program

The instruction ROM contains nine active instructions followed by NOP instructions.

| ROM address | Instruction | Expected effect |
|---:|---|---|
| 0 | `LOAD R1, [0]` | R1 = 10 |
| 1 | `LOAD R2, [1]` | R2 = 3 |
| 2 | `ADD R3, R1, R2` | R3 = 13 |
| 3 | `SUB R4, R3, R2` | R4 = 10 |
| 4 | `ADD R5, R4, R3` | R5 = 23 |
| 5 | `STORE R5, [2]` | RAM[2] = 23 |
| 6 | `SUB R6, R2, R1` | R6 = 249 |
| 7 | `STORE R6, [3]` | RAM[3] = 249 |
| 8 | `STORE R3, [4]` | RAM[4] = 13 |

## Simulation Results

### Register write-back

The simulation console reports the following register writes:

| Time | Register | Observed value (decimal) |
|---:|---|---:|
| 45 ns | R1 | 10 |
| 55 ns | R2 | 3 |
| 65 ns | R3 | 13 |
| 75 ns | R4 | 10 |
| 85 ns | R5 | 23 |
| 105 ns | R6 | 249 |

### Final data-memory values

The waveform shows the following stored values:

| RAM address | Value (hexadecimal) | Value (decimal) |
|---:|---:|---:|
| 2 | `17` | 23 |
| 3 | `F9` | 249 |
| 4 | `0D` | 13 |

### Simulation evidence

**Successful simulation console**

![Simulation console output](simulation/simulation_success.png)

**Simulation waveform**

![Simulation waveform](simulation/simulation_waveform.png)

The console output confirms the six register write-back events. The waveform provides evidence of signal activity and the final data-memory values.

## How to Run the Simulation

1. Open **AMD Vivado 2026.1**.
2. Create a new RTL project, or open an existing project.
3. Add these six files as **Design Sources**:
   - `alu.vhd`
   - `control_unit.vhd`
   - `reg_file.vhd`
   - `instr_mem.vhd`
   - `data_mem.vhd`
   - `cpu_pipeline.vhd`
4. Add `tb_cpu.vhd` under **Simulation Sources**.
5. Set `tb_cpu` as the simulation top.
6. Run **Run Behavioral Simulation**.
7. Check the Tcl Console for the register write-back messages.
8. Inspect the waveform for processor activity and data-memory results.

The testbench generates a 10 ns clock period and releases the active-high reset at 22 ns.

## Tools and Technologies

- VHDL
- AMD Vivado 2026.1
- Vivado XSim behavioral simulator

## Verification Scope and Limitations

This project demonstrates the fixed instruction program through behavioral simulation. The uploaded evidence includes the simulator console output and waveform.

- The testbench reports register write-back events but does not contain automatic expected-value assertions or a simulation stop condition.
- The design has no branch, jump, interrupt, or halt instruction.
- The program counter continues incrementing and wraps around its 8-bit range.
- The project has not been validated on a physical FPGA board.
- The 100 MHz figure is the testbench clock frequency; behavioral simulation alone does not prove that a physical FPGA implementation meets a 10 ns timing constraint.

## Possible Future Improvements

- Add a self-checking testbench with assertions.
- Add branch, jump, and halt instructions.
- Improve reset handling for the complete processor state.
- Add broader instruction and boundary-case testing.
- Perform FPGA synthesis, implementation, timing analysis, and board-level validation.

## Author

**Tarun Kumar Gaud**  
Electronics and Communication Department  
LDRP Institute of Technology and Research

---

This repository is an academic VHDL processor design with behavioral simulation evidence.
