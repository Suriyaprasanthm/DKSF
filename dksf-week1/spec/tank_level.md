# Block: tank_level
Purpose: Decodes a 4-bit village water-tank sensor reading and sensor health flag into a tank state, 4-LED wall indicator pattern, fail-safe pump control signal, and fault flag.

## Ports
| Name | Dir | Width | Description |
|---|---|---|---|
| level | in | 4 | 4-bit water level sensor reading (0 to 15) |
| sensor_ok | in | 1 | Sensor health status: `1` = healthy, `0` = faulty |
| state | out | 2 (`tank_state_e`) | Tank state enum from `lib/tank_pkg.sv`: `EMPTY`, `LOW`, `HALF`, `FULL` |
| led | out | 4 | 4-bit LED indicator output for the panchayat office wall |
| pump_on | out | 1 | Pump activation signal (active-high, fail-safe) |
| fault | out | 1 | Active-high sensor fault flag |

## Behaviour
R1. When `sensor_ok == 1'b0`, the circuit shall enter the fail-safe fault state regardless of `level`: `fault = 1'b1`, `pump_on = 1'b0`, `led = 4'b1010`, and `state = EMPTY`.
R2. When `sensor_ok == 1'b1` and `level` is in `0..2`, `state = EMPTY`, `led = 4'b0001`, `pump_on = 1'b1`, and `fault = 1'b0`.
R3. When `sensor_ok == 1'b1` and `level` is in `3..6`, `state = LOW`, `led = 4'b0011`, `pump_on = 1'b0`, and `fault = 1'b0`.
R4. When `sensor_ok == 1'b1` and `level` is in `7..11`, `state = HALF`, `led = 4'b0111`, `pump_on = 1'b0`, and `fault = 1'b0`.
R5. When `sensor_ok == 1'b1` and `level` is in `12..15`, `state = FULL`, `led = 4'b1111`, `pump_on = 1'b0`, and `fault = 1'b0`.
R6. Safety invariant: `pump_on` shall never be `1'b1` when `sensor_ok == 1'b0`, preventing dry-running pump damage.
R7. The module shall use `tank_state_e` from `lib/tank_pkg.sv` and purely combinational `always_comb` logic with fail-safe default assignments and no latches.

## Corner cases
- Threshold boundaries when `sensor_ok == 1`:
  - `level = 2` (`EMPTY`, pump ON) to `level = 3` (`LOW`, pump OFF).
  - `level = 6` (`LOW`) to `level = 7` (`HALF`).
  - `level = 11` (`HALF`) to `level = 12` (`FULL`).
- Extremes: `level = 0` (`EMPTY`, pump ON) and `level = 15` (`FULL`, pump OFF).
- Sensor fault during empty tank: `sensor_ok = 0, level = 0` must output `pump_on = 0, fault = 1, led = 4'b1010, state = EMPTY` (pump must stay OFF).
- Sensor fault during full tank: `sensor_ok = 0, level = 15` must also output `pump_on = 0, fault = 1, led = 4'b1010, state = EMPTY`.

## Assumptions
- Water level sensor produces a 4-bit unsigned integer from `0` (empty) to `15` (full).
- `sensor_ok` is active-high and independent of `level`.
- `lib/tank_pkg.sv` defines `tank_state_e`.

## How it is tested
- Exhaustive simulation over all 32 input combinations (`sensor_ok` in `{0, 1}` and `level` in `0..15`, checking 4 outputs each = 128 checks) via `tb/tb_tank_level.sv` and `dksf_check.py`.
- Verilator `-Wall` lint check ensuring zero warnings.
