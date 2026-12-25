# Debug log - Week 1

## Bug 1: Truncated carry-out in parameterized adder
Date: 2026-12-25    Block: adder (`rtl/adder.sv`)    Found by: checker (`dksf_check.py`)
Symptom: FAIL W=4 a=0 b=7 cin=1: got cout=1 sum=8, expected cout=0 sum=8 (adder scored 406/1518 checks)
Hypothesis: Before looking at waveforms, I suspected `cout` was connected to the wrong bit or the sum register was too narrow to capture the carry bit past bit `W-1`.
Root cause: `full` was declared as `logic [W-1:0] full;` instead of `logic [W:0] full;`, so `a + b + cin` truncated the true carry-out bit at index `W`. Then `assign cout = full[W-1];` wired the MSB of `sum` directly onto `cout` instead of the real carry out. Verilator `-Wall` also flags width expansion on `cin` and `a + b`.
Fix: Widened `full` to `logic [W:0] full;`, zero-extended all operands explicitly with `assign full = {1'b0, a} + {1'b0, b} + {{W{1'b0}}, cin};`, drove `sum = full[W-1:0]`, and drove `cout = full[W]`.
Proof: `python3 dksf_check.py --only adder` now passes 1518/1518 checks (512 exhaustive 4-bit cases plus 32-bit corners and 1,000 random vectors), and Kalam-SoC VP passes `week1_arith.elf` in both `rtl` and `shadow` views using the `week1_split` wrapper that chains two 16-bit adders through `cout`.
Lesson: Always size intermediate arithmetic signals to `W+1` bits and zero-extend operands explicitly so carry bits are never silently truncated.

## Bug 2: Inferred latch on decoder output when disabled
Date: 2026-12-25    Block: decoder (`rtl/decoder.sv`)    Found by: checker and lint (`dksf_check.py`)
Symptom: FAIL en=0 (after a=0): got y=00000001, expected 00000000 and Verilator lint reported %Warning-LATCH: rtl/decoder.sv:11:3: Latch inferred for signal 'y' (not all control paths of combinational always assign a value)
Hypothesis: I expected the `if (en)` block left `y` unassigned whenever `en` drops to `0`, causing simulation and synthesis to hold the previous one-hot value instead of clearing the output.
Root cause: `y = 8'b0;` was placed inside the `if (en)` branch instead of before it. On the `en == 0` path, no assignment executed inside `always_comb`, creating an unintended level-sensitive latch.
Fix: Moved `y = 8'b0;` to the top of the `always_comb` block before `if (en) begin y[a] = 1'b1; end`, so every control path assigns all bits of `y` without needing any lint waiver.
Proof: `python3 dksf_check.py --only decoder` now passes 1016/1016 checks (including every `en=1` to `en=0` transition) and `verilator --lint-only -Wall` reports 0 warnings on `rtl/decoder.sv`.
Lesson: Assign safe default values at the very top of every `always_comb` block so missing branches can never infer accidental latches.
