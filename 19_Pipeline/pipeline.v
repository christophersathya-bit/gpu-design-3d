`timescale 1ns/1ps
// The same three steps for ADD, SUB and MUL, one after another (slow) or overlapping (pipe).
module slow3(input clk, rst, input [15:0] code, output reg [7:0] pc, output reg [1:0] step, input [7:0] count, output done);
  reg [7:0] r [0:15]; reg [15:0] ir; reg [7:0] y; integer k; initial for (k = 0; k < 16; k = k + 1) r[k] = k;
  wire [7:0] a = r[ir[7:4]], b = r[ir[3:0]];
  assign done = pc == count;
  always @(posedge clk)
    if (rst) begin pc <= 0; step <= 0; ir <= 0; y <= 0; end
    else if (!done) case (step)
      0: begin ir <= code; step <= 1; end
      1: begin y <= ir[15:12] == 1 ? a + b : ir[15:12] == 2 ? a - b : a * b; step <= 2; end
      default: begin r[ir[11:8]] <= y; pc <= pc + 1; step <= 0; end
    endcase
endmodule
module pipe3(input clk, rst, input [15:0] code, output reg [7:0] pc, input [7:0] count, output done);
  reg [7:0] r [0:15]; reg [15:0] ir; reg v1, v2; reg [7:0] y; reg [3:0] rd; integer k; initial for (k = 0; k < 16; k = k + 1) r[k] = k;
  // forwarding: take the newest value straight from the step ahead
  wire [7:0] a = (v2 && rd == ir[7:4]) ? y : r[ir[7:4]], b = (v2 && rd == ir[3:0]) ? y : r[ir[3:0]];
  assign done = pc == count && !v1 && !v2;
  always @(posedge clk)
    if (rst) begin pc <= 0; v1 <= 0; v2 <= 0; ir <= 0; y <= 0; rd <= 0; end
    else begin
      v1 <= pc != count; if (pc != count) begin ir <= code; pc <= pc + 1; end            // fetch
      v2 <= v1; rd <= ir[11:8]; y <= ir[15:12] == 1 ? a + b : ir[15:12] == 2 ? a - b : a * b;   // execute
      if (v2) r[rd] <= y;                                                                // write
    end
endmodule
