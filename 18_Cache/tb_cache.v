`timescale 1ns/1ps
module tb_cache;
  reg clk = 0, rst = 1; always #5 clk = ~clk; integer i, n = 0, bad = 0;
  reg req = 0; reg [7:0] addr = 0; wire ready, hit; wire [7:0] data; integer t0, hits = 0; reg [7:0] list [0:31];
  cache dut(clk, rst, req, addr, ready, hit, data); always @(posedge clk) n = n + 1;
  initial begin
    list[0] = 0;
    list[1] = 1;
    list[2] = 2;
    list[3] = 3;
    list[4] = 4;
    list[5] = 5;
    list[6] = 6;
    list[7] = 7;
    list[8] = 8;
    list[9] = 9;
    list[10] = 10;
    list[11] = 11;
    list[12] = 12;
    list[13] = 13;
    list[14] = 14;
    list[15] = 15;
    list[16] = 0;
    list[17] = 16;
    list[18] = 32;
    list[19] = 48;
    list[20] = 0;
    list[21] = 16;
    list[22] = 32;
    list[23] = 48;
    list[24] = 0;
    list[25] = 16;
    list[26] = 32;
    list[27] = 48;
    list[28] = 0;
    list[29] = 16;
    list[30] = 32;
    list[31] = 48;
    repeat (2) @(posedge clk); #1 rst = 0;
    for (i = 0; i < 32; i = i + 1) begin @(posedge clk); #1 req = 1; addr = list[i]; t0 = n; while (!ready) @(posedge clk) #1; hits = hits + hit;
      if (data !== (list[i] * 3) % 256) bad = bad + 1; req = 0;
      $display("T addr=%0d hit=%0d clocks=%0d hits=%0d t0=%0d t1=%0d t2=%0d t3=%0d valid=%0d", addr, hit, n - t0, hits, dut.tag[0], dut.tag[1], dut.tag[2], dut.tag[3], dut.valid); end
    $display("TESTED %0d WRONG %0d", 32, bad); if (bad) $fatal(1); $finish;
  end
endmodule
