# MINI-MIPS: 32-bit Single-Cycle Processor with FPU

A single-cycle, MIPS-style 32-bit processor written in Verilog HDL, with a separate floating-point register file and an IEEE-754 single-precision adder/subtractor.

Built for **CS220: Computer Organisation** at IIT Kanpur (Prof. Debapriya Basu Roy), Jan–Apr 2025.

---

## Highlights

- **Single-cycle datapath**: every instruction fetches, decodes, executes, accesses memory and writes back in one clock cycle.
- **~40 instructions decoded** across R-type, I-type, J-type and floating-point formats.
- **Two register files**: 32 × 32-bit integer registers (`$0` hard-wired to zero) and 32 × 32-bit floating-point registers.
- **IEEE-754 FP adder/subtractor**: unpacks sign, exponent and mantissa, aligns exponents, adds or subtracts, normalises, and detects NaN inputs.
- **HI/LO registers** with signed and unsigned multiply-accumulate (`madd`, `maddu`).
- **Extended branches**: signed and unsigned greater-than / less-or-equal comparisons on top of `beq` / `bne`.

---

## Architecture

```mermaid
flowchart LR
    PC[Program Counter] --> IM[Instruction Memory<br/>1K x 32-bit]
    IM --> CU[Control Unit]
    IM --> RF[Integer Register File<br/>32 x 32-bit]
    IM --> FRF[FP Register File<br/>32 x 32-bit]
    RF --> ALU[ALU<br/>+ GT/LT/Zero flags]
    IM -->|sign / zero extend| ALU
    ALU --> DM[Data Memory]
    DM --> WB[Write-back Mux]
    ALU --> WB
    FRF --> FPU[FPU<br/>fp_adder + compare]
    FPU --> FRF
    FRF -->|mfc1| WB
    RF -->|mtc1| FRF
    WB --> RF
    ALU --> HL[HI / LO]
    CU -.control signals.-> RF & ALU & DM & FPU & FRF & PC
```

**Next-PC logic** chooses between `PC + 4`, a branch target (`PC + 4 + (imm << 2)`), or a jump target (`{PC+4[31:28], target, 00}`).

---

## Modules

| File | Module | What it does |
|---|---|---|
| `processor_top.v` | `processor_top` | Top-level datapath: PC, next-PC logic, operand muxes, write-back mux, HI/LO |
| `ControlUnit.v` | `control` | Decodes `opcode` / `funct` into 17 control signals (ALU op, FP op, RegDst, ALUSrc, branch type, memory, jump, HI/LO, FP transfers) |
| `ALU.v` | `ALU` | Integer ALU: add, sub, and, or, xor, nor, slt, seq, shifts (sll/srl/sra), 64-bit signed multiply into HI/LO; outputs Zero/GT/LT flags |
| `registers.v` | `Register_File`, `FP_Register_File` | Two 32 × 32-bit register files, two asynchronous reads and one synchronous write each |
| `FPU.v` | `FPU` | Floating-point unit: add.s, sub.s, mov.s, and c.eq.s / c.lt.s / c.le.s comparisons setting a condition code |
| `fp_adder.v` | `fp_adder` | IEEE-754 single-precision add/subtract with exponent alignment, normalisation and NaN detection |
| `InstructionMemory.v` | `InstructionMemory` | Parameterised 1K-word instruction memory, writable during program load |
| `testbench.v` | `testbench` | Simulation testbench exercising each instruction class |

---

## Instruction Set

| Class | Instructions |
|---|---|
| **R-type arithmetic / logic** | `add`, `sub`, `addu`, `subu`, `and`, `or`, `xor`, `slt` |
| **Shifts** | `sll`, `srl`, `sra` |
| **Multiply (HI/LO)** | `madd`, `maddu`, `mul` |
| **I-type arithmetic / logic** | `addi`, `addiu`, `andi`, `ori`, `xori`, `lui` |
| **Memory** | `lw`, `sw` |
| **Branches** | `beq`, `bne`, `bgt`, `bgtu`, `ble`, `bleu` |
| **Jumps** | `j`, `jal`, `jr` |
| **Floating point** | `add.s`, `sub.s`, `mul.s`, `mov.s`, `c.eq.s`, `c.lt.s`, `c.le.s`, `mfc1`, `mtc1` |

---

## Floating-Point Adder (`fp_adder.v`)

1. **Unpack** each operand into sign, 8-bit exponent and 24-bit significand (restoring the hidden leading 1).
2. **Handle special cases**: a NaN input returns NaN and raises `invalid_op`; a zero operand returns the other operand directly.
3. **Align**: shift the significand with the smaller exponent right by the exponent difference.
4. **Add or subtract** the aligned significands. Subtraction is implemented by flipping the sign of `b`.
5. **Normalise** the result and repack it into IEEE-754 format.

---

## Running the Simulation

The testbench drives one instruction at a time and prints the processor output on every change.

**Vivado:** create a project, add all `.v` files, set `testbench` as the simulation top, and run *Behavioral Simulation*.

**Icarus Verilog:**
```bash
iverilog -o mini_mips *.v
vvp mini_mips
```

The testbench covers R-type arithmetic (`add`), I-type arithmetic (`addi`), loads and stores (`sw` / `lw`), branches (`beq`), jumps (`j`), and floating-point operations (`add.s`, `mov.s`).

---

## Design Notes and Limitations

- **Single-cycle by design.** The clock period has to cover the slowest instruction. A 5-stage pipeline with forwarding and hazard detection would be the natural next step.
- **Denormals are flushed to zero** in the FP adder, and rounding uses truncation, not round-to-nearest-even.
- **FP comparisons** compare the raw bit patterns, which orders same-sign values correctly but not all negative floats.

---

## Tech

Verilog HDL · Xilinx Vivado · Icarus Verilog
