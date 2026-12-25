# Block: adder
Purpose: Computes the unsigned/two's-complement sum and carry-out of two parameterized W-bit operands plus a 1-bit carry-in.

## Ports
| Name | Dir | Width | Description |
|---|---|---|---|
| a | in | W | First W-bit operand (default W = 4) |
| b | in | W | Second W-bit operand (default W = 4) |
| cin | in | 1 | Carry-in bit |
| sum | out | W | Lower W bits of a + b + cin |
| cout | out | 1 | Carry-out bit (bit W of the (W+1)-bit sum) |

## Behaviour
R1. The concatenated (W+1)-bit output `{cout, sum}` shall equal `{1'b0, a} + {1'b0, b} + cin` for all combinations of `a`, `b`, and `cin`.
R2. The module shall be purely combinational with zero state and zero latches.
R3. The module shall support any parameter width `W >= 1`, including `W = 4`, `W = 16` (used in `week1_split/alu_adder.sv`), and `W = 32` (used in `week1/alu_adder.sv`).
R4. Zero-extension to `W + 1` bits before addition shall ensure no bit truncation occurs on `cout` or `sum`.

## Corner cases
- All zeros: `a = 0, b = 0, cin = 0` produces `sum = 0, cout = 0`.
- Full carry propagation across all bits: `a = 32'hFFFFFFFF, b = 32'h1, cin = 0` and `a = 32'hFFFFFFFF, b = 32'h0, cin = 1` both produce `sum = 0, cout = 1`.
- Maximum inputs: `a = 32'hFFFFFFFF, b = 32'hFFFFFFFF, cin = 1` produces `sum = 32'hFFFFFFFF, cout = 1`.
- Signed boundary values: `a = 32'h7FFFFFFF, b = 32'h1, cin = 0` produces `sum = 32'h80000000, cout = 0` (no unsigned carry-out).
- Two MSB-set operands: `a = 32'h80000000, b = 32'h80000000, cin = 0` produces `sum = 0, cout = 1`.
- Half-adder chaining: when two 16-bit adders are chained via `cout` to `cin`, carry crossing bit 15 must propagate correctly to bit 16.

## Assumptions
- Parameter `W` is an integer >= 1.
- Inputs are 2-state binary values (0 or 1) during functional verification.

## How it is tested
- Exhaustive simulation at `W = 4` (all 512 combinations of `a`, `b`, and `cin`).
- Directed corner cases and 1,000 pseudo-random tests at `W = 32` via `tb/tb_adder.sv` and `dksf_check.py`.
- Integrated CPU verification inside Kalam-SoC VP (`alu_adder` in `shadow` and `rtl` views) with both `week1` and `week1_split` wrappers using `week1_arith.elf`.
