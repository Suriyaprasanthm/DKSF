# Block: mux4
Purpose: Selects one of four parameterized W-bit data inputs based on a 2-bit select signal.

## Ports
| Name | Dir | Width | Description |
|---|---|---|---|
| d0 | in | W | Data input selected when `sel == 2'd0` (default W = 8) |
| d1 | in | W | Data input selected when `sel == 2'd1` |
| d2 | in | W | Data input selected when `sel == 2'd2` |
| d3 | in | W | Data input selected when `sel == 2'd3` |
| sel | in | 2 | 2-bit channel select |
| y | out | W | Selected W-bit output data |

## Behaviour
R1. When `sel == 2'd0`, `y` shall equal `d0`.
R2. When `sel == 2'd1`, `y` shall equal `d1`.
R3. When `sel == 2'd2`, `y` shall equal `d2`.
R4. When `sel == 2'd3` (and in the `default` branch), `y` shall equal `d3`.
R5. The selection logic shall use `always_comb` with a `case` statement so all select values are covered without inferring latches.

## Corner cases
- All four channels distinct values while sweeping `sel` through `0, 1, 2, 3`.
- All data inputs equal to `'0` or all ones `'1`.
- Rapid toggling of `sel` with constant inputs and rapid toggling of unselected inputs (output must track only the selected channel).
- Non-default widths `W` (e.g., `W = 1`, `W = 8`, `W = 32`).

## Assumptions
- Parameter `W` is an integer >= 1.
- Inputs are standard 2-state binary vectors.

## How it is tested
- Directed sweep covering `sel = 0..3` followed by 996 pseudo-random vectors at `W = 8` (1,000 total checks) in `tb/tb_mux4.sv` via `dksf_check.py`, including alternate random seeds such as `--seed 7`.
- Verilator `-Wall` lint check ensuring zero warnings.
