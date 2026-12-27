`timescale 1ns/1ps
module full_adder(input a, b, cin, output s, cout);
  wire p, g, t;
  xor x1(p, a, b);  xor x2(s, p, cin);
  and a1(g, a, b);  and a2(t, p, cin);  or o1(cout, g, t);
endmodule
module adder4(input [3:0] a, b, input cin, output [3:0] s, output cout);
  wire [4:0] c;  assign c[0] = cin;  assign cout = c[4];
  genvar i;
  generate for (i = 0; i < 4; i = i + 1) begin : bitcell
    full_adder fa(a[i], b[i], c[i], s[i], c[i+1]);
  end endgenerate
endmodule
