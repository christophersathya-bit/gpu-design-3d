`timescale 1ns/1ps
// Tries every pair of 4-bit numbers, with and without a carry in: 16 x 16 x 2 = 512 cases.
module tb_adder;
  reg [3:0] a, b; reg cin; wire [3:0] s; wire cout;
  integer i, tested, wrong;
  adder4 dut(a, b, cin, s, cout);
  initial begin
    tested = 0; wrong = 0;
    for (i = 0; i < 512; i = i + 1) begin
      {a, b, cin} = i[8:0]; #1;
      tested = tested + 1;
      if ({cout, s} !== {1'b0, a} + {1'b0, b} + {4'b0, cin}) wrong = wrong + 1;
    end
    $display("TESTED %0d WRONG %0d", tested, wrong);
    if (wrong != 0) $fatal(1);
    $finish;
  end
endmodule
