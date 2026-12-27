`timescale 1ns/1ps
// A new pair of random tables on every tick; each answer must appear exactly two ticks later.
module tb_mat4;
  reg clk; reg [127:0] a, b; wire [127:0] y; reg [127:0] want [0:1003]; reg [7:0] s;
  integer n, r, c, k, tested, wrong;
  mat4 dut(clk, a, b, y);
  always #5 clk = ~clk;                    // 10 ns for each tick
  initial begin
    clk = 0; tested = 0; wrong = 0;
    for (n = 0; n < 1002; n = n + 1) begin
      @(negedge clk);
      if (n >= 2) for (k = 0; k < 16; k = k + 1) begin
        tested = tested + 1; if (y[8*k +: 8] !== want[n-2][8*k +: 8]) wrong = wrong + 1;
      end
      a = {$random, $random, $random, $random}; b = {$random, $random, $random, $random};
      for (r = 0; r < 4; r = r + 1) for (c = 0; c < 4; c = c + 1) begin
        s = 0; for (k = 0; k < 4; k = k + 1) s = s + a[8*(4*r + k) +: 8] * b[8*(4*k + c) +: 8];
        want[n][8*(4*r + c) +: 8] = s;
      end
    end
    $display("1000 pairs of tables, answer after 2 ticks");
    $display("TESTED %0d WRONG %0d", tested, wrong);
    if (wrong != 0) $fatal(1);
    $finish;
  end
endmodule
