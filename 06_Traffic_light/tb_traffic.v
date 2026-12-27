`timescale 1ns/1ps
module tb_traffic;
  reg clk = 0, rst = 1; wire g, y, r; wire [1:0] state, left; integer i, bad = 0;
  traffic dut(clk, rst, g, y, r, state, left);
  always #5 clk = ~clk;
  // one round is 9 ticks: green 4, yellow 2, red 3
  wire [2:0] want = ((i - 1) % 9 < 4) ? 3'b100 : ((i - 1) % 9 < 6) ? 3'b010 : 3'b001;
  initial begin
    for (i = 0; i < 28; i = i + 1) begin
      @(negedge clk); rst = i < 2;
      @(posedge clk); #1;
      $display("T rst=%0d green=%0d yellow=%0d red=%0d left=%0d", rst, g, y, r, left);
      if (i > 0 && {g, y, r} !== want) bad = bad + 1;
    end
    $display("TESTED 27 WRONG %0d", bad); if (bad) $fatal(1); $finish;
  end
endmodule
