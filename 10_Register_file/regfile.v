`timescale 1ns/1ps
module regfile(input clk, we, input [3:0] wa, ra, rb, input [7:0] wd, output [7:0] a, b);
  reg [7:0] r [0:15];
  integer k; initial for (k = 0; k < 16; k = k + 1) r[k] = 0;
  assign a = r[ra], b = r[rb];                 // two reads at any time
  always @(posedge clk) if (we) r[wa] <= wd;   // one write on the clock tick
endmodule
