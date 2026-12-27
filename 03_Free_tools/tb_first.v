`timescale 1ns/1ps
module tb_first;
  reg a, b; wire y; integer i, wrong;
  first dut(a, b, y);
  initial begin
    $dumpfile("first.vcd"); $dumpvars(0, tb_first); wrong = 0;
    for (i = 0; i < 4; i = i + 1) begin
      {a, b} = i[1:0]; #10;
      if (y !== (i == 3)) wrong = wrong + 1;
    end
    $display("TESTED 4 WRONG %0d", wrong);
    $finish;
  end
endmodule
