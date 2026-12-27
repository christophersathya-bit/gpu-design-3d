`timescale 1ns/1ps
// Draws triangles into a picture of W x H pixels, one pixel per clock, with a depth test.
module raster #(parameter W = 64, H = 48)(input clk, rst, start, input signed [11:0] x0, y0, x1, y1, x2, y2,
    input signed [23:0] za, zb, zc, input [5:0] color, output reg busy, output reg [7:0] px, py, output covered, output write);
  reg [5:0] picture [0:W*H-1]; reg [15:0] depth [0:W*H-1];
  integer k; initial for (k = 0; k < W*H; k = k + 1) begin picture[k] = 0; depth[k] = 16'hffff; end
  wire signed [11:0] x = {4'b0, px}, y = {4'b0, py};
  // edge functions: which side of each edge is this pixel on?
  wire signed [24:0] e0 = (x1 - x0) * (y - y0) - (y1 - y0) * (x - x0);
  wire signed [24:0] e1 = (x2 - x1) * (y - y1) - (y2 - y1) * (x - x1);
  wire signed [24:0] e2 = (x0 - x2) * (y - y2) - (y0 - y2) * (x - x2);
  assign covered = busy && e0 >= 0 && e1 >= 0 && e2 >= 0;
  wire signed [35:0] zfull = za * x + zb * y + zc; wire [15:0] z = zfull[23:8];
  wire [15:0] at = py * W + px;
  assign write = covered && z < depth[at];                 // nearer than what is already there
  always @(posedge clk)
    if (rst) begin busy <= 0; px <= 0; py <= 0; end
    else if (start) begin busy <= 1; px <= 0; py <= 0; end
    else if (busy) begin
      if (write) begin picture[at] <= color; depth[at] <= z; end
      if (px == W - 1) begin px <= 0; if (py == H - 1) busy <= 0; else py <= py + 1; end else px <= px + 1;
    end
endmodule
