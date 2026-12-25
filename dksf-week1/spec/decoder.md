# Block: decoder
Purpose: Decodes a 3-bit binary address into an 8-bit one-hot output when enabled, or drives all zeros when disabled.

## Ports
| Name | Dir | Width | Description |
|---|---|---|---|
| en | in | 1 | Active-high output enable |
| a | in | 3 | 3-bit select address (0 to 7) |
| y | out | 8 | 8-bit one-hot decoded output (or `8'b0` when disabled) |

## Behaviour
R1. When `en == 1'b1`, exactly one bit of `y` shall be asserted: `y == (8'b1 << a)`, and all other bits shall be `0`.
R2. When `en == 1'b0`, all bits of `y` shall be driven to `8'b0000_0000` regardless of `a`.
R3. `y` shall be assigned unconditionally to `8'b0` at the start of the `always_comb` block before checking `en`, ensuring purely combinational logic with no inferred latch.

## Corner cases
- Disabling `en` immediately after each active address `a = 0..7` (verifies no previous one-hot value is latched).
- Minimum address `a = 3'd0` (`y = 8'b0000_0001`) and maximum address `a = 3'd7` (`y = 8'b1000_0000`).
- Changing `a` while `en == 0` must keep `y == 8'b0000_0000`.

## Assumptions
- Active-high enable `en`.
- Inputs are 2-state binary values.

## How it is tested
- Exhaustive enabled/disabled transition check across all 8 addresses (16 directed checks) plus 1,000 pseudo-random checks in `tb/tb_decoder.sv` via `dksf_check.py`.
- Verilator `-Wall` lint check ensuring zero `LATCH` warnings and no lint waivers.
