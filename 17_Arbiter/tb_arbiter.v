`timescale 1ns/1ps
module tb_arbiter;
  reg clk = 0, rst = 1; always #5 clk = ~clk; integer i, n = 0, bad = 0;
  reg [3:0] req = 0, we = 0; reg [31:0] addr = 0, wdata = 0; wire [3:0] ack; wire [7:0] rdata, ma, mw; wire mwe; reg [7:0] mem [0:255], model [0:255];
  arbiter #(4, 2) dut(clk, rst, req, we, addr, wdata, ack, rdata, mwe, ma, mw, mem[ma]); always @(posedge clk) if (mwe) mem[ma] <= mw;
  reg show = 1; integer k, total = 0; integer served [0:3];
  always @(negedge clk) if (!rst) begin
    if (show) $display("T req=%0d ack=%0d active=%0d who=%0d s0=%0d s1=%0d s2=%0d s3=%0d", req, ack, dut.active, dut.who, served[0], served[1], served[2], served[3]);
    if ((ack & (ack - 1)) != 0) bad = bad + 1;          // never two at once
    for (k = 0; k < 4; k = k + 1) if (ack[k]) begin served[k] = served[k] + 1; total = total + 1; if (we[k]) model[addr[8*k +: 8]] = wdata[8*k +: 8]; else if (rdata !== model[addr[8*k +: 8]]) bad = bad + 1; req[k] = 0; end end
  initial begin
    for (i = 0; i < 256; i = i + 1) begin mem[i] = i; model[i] = i; end for (i = 0; i < 4; i = i + 1) served[i] = 0;
    repeat (2) @(posedge clk); #1 rst = 0; @(posedge clk); #1 req = 4'b1111; addr = 32'h03020100; wait (req == 0); repeat (1) @(posedge clk); #1 req = 4'b1010; wait (req == 0); @(posedge clk); #1 show = 0;
    for (i = 0; i < 4000; i = i + 1) begin @(posedge clk); #1; for (k = 0; k < 4; k = k + 1) if (!req[k] && $urandom % 3 == 0) begin req[k] = 1; we[k] = $urandom; addr[8*k +: 8] = 64 * k + $urandom % 64; wdata[8*k +: 8] = $urandom; end end
    for (i = 0; i < 4; i = i + 1) if (served[i] < 200) bad = bad + 1;   // nobody is forgotten
    $display("TESTED %0d WRONG %0d", total, bad); if (bad) $fatal(1); $finish;
  end
endmodule
