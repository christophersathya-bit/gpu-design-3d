`timescale 1ns/1ps
module traffic(input clk, rst, output green, yellow, red, output reg [1:0] state, output reg [1:0] left);
  localparam G = 0, Y = 1, R = 2;
  always @(posedge clk)
    if (rst)            begin state <= G; left <= 3; end
    else if (left != 0) left <= left - 1;
    else case (state)
      G:       begin state <= Y; left <= 1; end
      Y:       begin state <= R; left <= 2; end
      default: begin state <= G; left <= 3; end
    endcase
  assign green = state == G, yellow = state == Y, red = state == R;
endmodule
