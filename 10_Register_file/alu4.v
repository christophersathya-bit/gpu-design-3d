`timescale 1ns/1ps
// 4-bit ALU, unsigned inputs.  op: 0 add, 1 subtract, 2 multiply, 3 compare.  Needs adder4.v
module mul4(input [3:0] a, b, output [7:0] p);
  wire [3:0] r0 = a & {4{b[0]}}, r1 = a & {4{b[1]}}, r2 = a & {4{b[2]}}, r3 = a & {4{b[3]}};
  wire [3:0] s1, s2, s3; wire c1, c2, c3;
  adder4 u1({1'b0, r0[3:1]}, r1, 1'b0, s1, c1);
  adder4 u2({c1, s1[3:1]},   r2, 1'b0, s2, c2);
  adder4 u3({c2, s2[3:1]},   r3, 1'b0, s3, c3);
  assign p = {c3, s3, s2[0], s1[0], r0[0]};
endmodule
module alu4(input [3:0] a, b, input [1:0] op, output [7:0] y);
  wire sub = op[0];                                  // compare also subtracts
  wire [3:0] s; wire cout; wire [7:0] prod;
  adder4 u_add(a, b ^ {4{sub}}, sub, s, cout);       // a - b = a + ~b + 1
  mul4   u_mul(a, b, prod);
  wire lt = ~cout, eq = ~|s, gt = ~(lt | eq);
  wire [7:0] addsub = {{3{sub & ~cout}}, cout ^ sub, s};
  assign y = op[1] ? (op[0] ? {5'b0, gt, eq, lt} : prod) : addsub;
endmodule
