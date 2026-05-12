# Encryption/Decryption Hardware Accelerator

A custom hardware accelerator for the Tiny Encryption Algorithm (TEA),
designed in Verilog and integrated with a RISC-V processor over the
Wishbone bus. Demonstrates end-to-end HW/SW co-design: software baseline
in C, custom hardware FSM design, SystemVerilog verification, and
performance characterization against the pure-software path.

**Authors:** Hadassah Faur, Sharon Biran
**Course:** RISC-V & AI Hackathon, Ruppin Academic Center

---

## Overview

TEA (Tiny Encryption Algorithm) is a lightweight block cipher that runs a
32-round loop of shift/add/XOR operations over a 64-bit data block and a
128-bit key. Running it purely in software costs roughly 4,900 cycles per
encryption on the RISC-V core — the loop dominates runtime.

This project replaces that loop with a dedicated hardware accelerator: two
custom Verilog modules (one for encryption, one for decryption), each
implemented as a finite-state machine that performs all 32 rounds directly
in hardware. The C firmware then offloads the operation to the accelerator
and reads the result back, achieving roughly a 10× speedup.

## Architecture

The accelerator is organized in three layers inside `accelerator_top`:

- **`accelerator_core`** — encryption and decryption FSM modules
- **`accelerator_regs`** — shared registers for inputs (`vin0`, `vin1`),
  the 128-bit key (`k0`–`k3`), and outputs (`vout0`, `vout1`)
- **Wishbone interface + CPU interface** — bus connectivity to the RISC-V core
  *(framework-provided)*

### Encryption FSM
`IDLE → UPDATE_SUM → UPDATE_V0 → UPDATE_V1 → (loop 32×) → DONE`

### Decryption FSM
`IDLE → UPDATE_SUM → UPDATE_V1 → UPDATE_V0 → (loop 32×) → DONE`

Both FSMs use `delta = 0x9e3779b9` (the TEA constant) and share the key
registers, so encryption and decryption can run alternately without
reloading the key.

## Results

Performance measured using on-chip cycle and instruction counters,
averaged over three runs:

| Operation   | Software (cycles) | Hardware (cycles) | Speedup |
|-------------|-------------------|-------------------|---------|
| Encryption  | ~4,906            | ~508              | **~9.7×** |
| Decryption  | ~4,809            | ~506              | **~9.5×** |

Instruction count drops from ~1,436 to ~194 per encryption (~7.4× reduction).

## Repository Contents

### Verification (SystemVerilog testbenches)

- `enc_wishbone_accelerator_tb.sv` + `enc_wishbone_accelerator_tb_include.svh`
  — encryption module testbench
- `dec_wishbone_accelerator_tb.sv` + `dec_wishbone_accelerator_tb_include.svh`
  — decryption module testbench
- `enc_dec_wishbone_accelerator_tb.sv` + `enc_dec_wishbone_accelerator_tb_include.svh`
  — integrated system testbench

### Design Documentation

- [`Encryption Unit.pdf`](./Encryption%20Unit.pdf) — encryption FSM design,
  state-machine diagram, and Wishbone simulation waveforms
- [`Decryption Unit.pdf`](./Decryption%20Unit.pdf) — decryption FSM design,
  state-machine diagram, and Wishbone simulation waveforms
- [`encryption and decryption unit.pdf`](./encryption%20and%20decryption%20unit.pdf)
  — integrated system block diagram, full waveform, and Segger timing results
- [`SW implementation.pdf`](./SW%20implementation.pdf) — software baseline
  C implementation and cycle/instruction benchmarking

## Tools

- **Verilog / HDL** — accelerator FSM design
- **SystemVerilog** — testbenches and waveform-level verification
- **Wishbone bus** — accelerator-to-CPU interconnect (framework-provided)
- **RISC-V toolchain (C)** — firmware and benchmarking via cycle/instruction
  counters
- **Segger** — on-target simulation and timing readout

## Scope of My Work

- Verilog FSM design for the encryption and decryption accelerator modules
- SystemVerilog testbenches and waveform-level verification for both modules
- C firmware that drives the accelerator and benchmarks it against the SW path

The Wishbone bus wrapper and CPU interface were provided by the course framework.
