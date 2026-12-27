`timescale 1ns/1ps
// A circuit that can do only one thing: multiply two 4 x 4 tables of 8-bit numbers.
// 64 multipliers work at the same time, so a new answer can come out on every clock tick.
module mat4(input clk, input [127:0] a, b, output reg [127:0] y);
  reg [7:0] p [0:63];                      // the 64 products
  integer r, c, k;
  always @(posedge clk)
    for (r = 0; r < 4; r = r + 1)
      for (c = 0; c < 4; c = c + 1) begin
        for (k = 0; k < 4; k = k + 1)
          p[16*r + 4*c + k] <= a[8*(4*r + k) +: 8] * b[8*(4*k + c) +: 8];      // tick 1: multiply
        y[8*(4*r + c) +: 8] <= p[16*r + 4*c] + p[16*r + 4*c + 1] + p[16*r + 4*c + 2] + p[16*r + 4*c + 3];   // tick 2: add
      end
endmodule
