// -----------------------------------------------------------------------------
// A2 comparator: Parameterized W-bit unsigned/two's-complement comparator.
// Author: Suriya Prasanth M
// Spec: exactly one of lt, eq, gt is 1.
//   is_signed = 0: a and b are unsigned.
//   is_signed = 1: a and b are two's complement (e.g. 4'b1111 = -1 < 4'b0001).
// -----------------------------------------------------------------------------
module comparator #(parameter int W = 4) (
  input  logic [W-1:0] a,
  input  logic [W-1:0] b,
  input  logic         is_signed,
  output logic         lt,
  output logic         eq,
  output logic         gt
);
  logic a_lt_b;

  always_comb begin
    if (is_signed) begin
      a_lt_b = ($signed(a) < $signed(b));
    end else begin
      a_lt_b = (a < b);
    end
    eq = (a == b);
    lt = a_lt_b;
    gt = (~eq) & (~a_lt_b);
  end
endmodule
