`timescale 1ns/1ps
// Picture memory: one side writes pixels, the other side reads them out in screen order.
module framebuffer #(parameter W = 64, H = 48)(input clk, rst, we, input [15:0] waddr, input [5:0] wdata,
    output reg [7:0] sx, sy, output [5:0] pixel);
  reg [5:0] picture [0:W*H-1]; integer k; initial for (k = 0; k < W*H; k = k + 1) picture[k] = 0;
  assign pixel = picture[sy * W + sx];                    // two bits each for red, green and blue
  always @(posedge clk) begin
    if (we) picture[waddr] <= wdata;
    if (rst) begin sx <= 0; sy <= 0; end
    else if (sx == W - 1) begin sx <= 0; sy <= (sy == H - 1) ? 0 : sy + 1; end
    else sx <= sx + 1;
  end
endmodule
