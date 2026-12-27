`timescale 1ns/1ps
module tb_counter;
  reg clk = 0, rst = 1, en = 1; wire [3:0] q; integer i, bad = 0; reg [3:0] want = 0;
  counter4 dut(clk, rst, en, q);
  always #5 clk = ~clk;
  initial begin
    for (i = 0; i < 24; i = i + 1) begin
      @(negedge clk); rst = i < 2; en = !(i >= 8 && i <= 10);
      @(posedge clk); #1; want = rst ? 0 : want + en;
      $display("T rst=%0d en=%0d q=%0d", rst, en, q);
      if (q !== want) bad = bad + 1;
    end
    $display("TESTED 24 WRONG %0d", bad); if (bad) $fatal(1); $finish;
  end
endmodule
