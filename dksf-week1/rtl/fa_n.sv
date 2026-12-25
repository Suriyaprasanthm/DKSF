// -----------------------------------------------------------------------------
// A4 Gate Golf: full adder, {cout, sum} = a + b + cin, using 9 nand2 instances.
// Author: Suriya Prasanth M
// -----------------------------------------------------------------------------
module fa_n (input logic a, input logic b, input logic cin, output logic sum, output logic cout);
  logic n1, n2, n3, x1, n4, n5, n6;
  nand2 g1 (.a(a),   .b(b),   .y(n1));
  nand2 g2 (.a(a),   .b(n1),  .y(n2));
  nand2 g3 (.a(b),   .b(n1),  .y(n3));
  nand2 g4 (.a(n2),  .b(n3),  .y(x1));
  nand2 g5 (.a(x1),  .b(cin), .y(n4));
  nand2 g6 (.a(x1),  .b(n4),  .y(n5));
  nand2 g7 (.a(cin), .b(n4),  .y(n6));
  nand2 g8 (.a(n5),  .b(n6),  .y(sum));
  nand2 g9 (.a(n1),  .b(n4),  .y(cout));
endmodule
