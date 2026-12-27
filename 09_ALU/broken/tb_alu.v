`timescale 1ns/1ps
module tb_alu;
  reg [3:0] a, b; reg [1:0] op; wire [7:0] y; reg [7:0] want; integer k, bad;
  alu4 dut(a, b, op, y);
  initial begin
    $dumpfile("alu.vcd"); $dumpvars(0, tb_alu); bad = 0;
    for (k = 0; k < 1024; k = k + 1) begin
      {op, a, b} = k[9:0]; #1;
      case (op)
        0: want = {4'b0, a} + {4'b0, b};
        1: want = {4'b0, a} - {4'b0, b};
        2: want = {4'b0, a} * {4'b0, b};
        3: want = {5'b0, a > b, a == b, a < b};
      endcase
      $display("ALU %0d %0d %0d %0d", op, a, b, y);
      if (y !== want) bad = bad + 1;
    end
    $display("TESTED 1024 WRONG %0d", bad);
    if (bad != 0) $fatal(1);
    $finish;
  end
endmodule
