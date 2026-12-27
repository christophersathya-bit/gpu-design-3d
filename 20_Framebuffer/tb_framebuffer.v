`timescale 1ns/1ps
module tb_framebuffer;
  reg clk = 0, rst = 1; always #5 clk = ~clk; integer i, n = 0, bad = 0;
  reg we = 0; reg [15:0] wa = 0; reg [5:0] wd = 0; wire [7:0] sx, sy; wire [5:0] pixel; integer x, y, q, k, seen = 0;
  framebuffer dut(clk, rst, we, wa, wd, sx, sy, pixel);
  function [5:0] color(input integer x, y); color = {y[5:4], x[5:4], x[3] ^ y[3], 1'b0}; endfunction
  task show; for (q = 0; q < 48; q = q + 1) begin $write("P "); for (k = 0; k < 64; k = k + 1) $write("%c", 48 + dut.picture[q * 64 + k]); $write("\n"); end endtask
  initial begin
    @(negedge clk); for (y = 0; y < 48; y = y + 1) begin for (x = 0; x < 64; x = x + 1) begin we = 1; wa = y * 64 + x; wd = color(x, y); @(negedge clk); end if (y % 4 == 3) show; end
    we = 0; rst = 0; for (i = 0; i < 3072; i = i + 1) begin if (sx !== i % 64 || sy !== i / 64 || pixel !== color(sx, sy)) bad = bad + 1; @(negedge clk); end
    $display("TESTED %0d WRONG %0d", 3072, bad); if (bad) $fatal(1); $finish;
  end
endmodule
