# Block: comparator
Purpose: Compares two parameterized W-bit operands as either unsigned or two's-complement signed numbers and outputs one-hot `lt`, `eq`, and `gt` flags.

## Ports
| Name | Dir | Width | Description |
|---|---|---|---|
| a | in | W | First W-bit operand (default W = 4) |
| b | in | W | Second W-bit operand (default W = 4) |
| is_signed | in | 1 | Mode select: `0` for unsigned, `1` for two's-complement signed |
| lt | out | 1 | High when `a` is strictly less than `b` |
| eq | out | 1 | High when `a` equals `b` |
| gt | out | 1 | High when `a` is strictly greater than `b` |

## Behaviour
R1. For every input combination, exactly one of `lt`, `eq`, and `gt` shall be `1'b1` and the other two shall be `1'b0`.
R2. When `is_signed == 1'b0`, `a` and `b` shall be compared as unsigned W-bit integers.
R3. When `is_signed == 1'b1`, `a` and `b` shall be compared as W-bit two's-complement signed integers using `$signed(a)` and `$signed(b)`.
R4. The module shall be purely combinational and support any width `W >= 1`, including `W = 4` (unit test) and `W = 32` (Kalam-SoC VP `br_cmp`).

## Corner cases
- Opposite-sign comparison: for `W = 4`, `4'b1111` vs `4'b0001` gives `lt = 1` when `is_signed = 1` (`-1` vs `+1`), and `gt = 1` when `is_signed = 0` (`15` vs `1`).
- Most-negative vs most-positive: for `W = 4`, `4'b1000` (`-8`) vs `4'b0111` (`+7`) gives `lt = 1` signed and `gt = 1` unsigned.
- Equal operands: `a == b` always sets `eq = 1`, including `0 == 0`, all-ones `==` all-ones, and min-signed `==` min-signed.
- Same behavior at `W = 32` for RISC-V branches (`BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`).

## Assumptions
- Parameter `W` is an integer >= 1.
- Signed inputs use standard two's-complement representation.

## How it is tested
- Exhaustive simulation at `W = 4` for all 512 combinations (256 unsigned + 256 signed) via `tb/tb_comparator.sv` and `dksf_check.py`.
- Integrated CPU verification inside Kalam-SoC VP (`br_cmp` in `shadow` and `rtl` views) running `week1_arith.elf` checks 13 through 22.
