`timescale 1ns/1ps
module tb_gpu;
  reg clk = 0, rst = 1, start = 0; wire done; integer i, n = 0, bad = 0; reg [7:0] want [0:255];
  gpu #(1, 1, 2) dut(clk, rst, start, 8'd1, done);
  always #5 clk = ~clk;
  initial begin
    #1; for (i = 0; i < 256; i = i + 1) want[i] = 0;
    dut.prog[0] = 16'h6105;
    dut.prog[1] = 16'h6200;
    dut.prog[2] = 16'h6301;
    dut.prog[3] = 16'h6400;
    dut.prog[4] = 16'h1221;
    dut.prog[5] = 16'h2113;
    dut.prog[6] = 16'h4014;
    dut.prog[7] = 16'h5404;
    dut.prog[8] = 16'h8042;
    dut.prog[9] = 16'hf000;
    want[0] = 15;
    repeat (2) @(negedge clk); rst = 0; start = 1; @(negedge clk); start = 0;
    while (!done && n < 20000) @(negedge clk);
    for (i = 0; i < 256; i = i + 1) if (dut.mem[i] !== want[i]) bad = bad + 1;
    $display("CYCLES %0d", n); $display("TESTED 256 WRONG %0d", bad); if (bad || !done) $fatal(1); $finish;
  end
  always @(negedge clk) if (!rst) begin n = n + 1;
    if (1) $display("T n=%0d next=%0d mwe=%0d maddr=%0d mwd=%0d arb=%0d who=%0d ack=%0d req=%0d st0=%0d pc0=%0d mask0=%0d ir0=%0d first0=%0d c0t0r1=%0d c0t0r2=%0d c0t0r3=%0d c0t0r4=%0d c0t0r5=%0d c0t0fl=%0d", n, dut.next, dut.m_we, dut.m_addr, dut.m_wdata, dut.arb.active, dut.arb.who, dut.ack, dut.req, dut.cores[0].u.state, dut.cores[0].u.pc, dut.cores[0].u.mask, dut.cores[0].u.instr, dut.cores[0].u.first, dut.cores[0].u.lane[0].r[1], dut.cores[0].u.lane[0].r[2], dut.cores[0].u.lane[0].r[3], dut.cores[0].u.lane[0].r[4], dut.cores[0].u.lane[0].r[5], dut.cores[0].u.lane[0].flags);
  end
endmodule
