`timescale 1ns/1ps
module tb_lsu;
  reg clk = 0, rst = 1; always #5 clk = ~clk; integer i, n = 0, bad = 0;
  reg go = 0, store = 0, ack = 0; reg [7:0] a = 0, d = 0, rdata = 0; wire busy, req, we; wire [7:0] value, addr, wdata;
  lsu dut(clk, rst, go, store, a, d, busy, value, req, we, addr, wdata, ack, rdata);
  reg [7:0] mem [0:7]; reg [7:0] model [0:7]; integer w, wait_for = 3; reg show = 1;
  always @(posedge clk) begin ack <= 0; if (req && !ack) begin w = w + 1; if (w == wait_for) begin ack <= 1; w = 0; if (we) mem[addr[2:0]] <= wdata; rdata <= mem[addr[2:0]]; end end end
  always @(negedge clk) if (show && !rst) $display("T go=%0d store=%0d a=%0d d=%0d busy=%0d req=%0d ack=%0d value=%0d m0=%0d m1=%0d m2=%0d m3=%0d m4=%0d m5=%0d m6=%0d m7=%0d", go, store, a, d, busy, req, ack, value, mem[0], mem[1], mem[2], mem[3], mem[4], mem[5], mem[6], mem[7]);
  task access(input s, input [7:0] x, v); begin @(posedge clk); #1 go = 1; store = s; a = x; d = v; @(posedge clk); #1 go = 0; while (busy) @(posedge clk) #1; end endtask
  initial begin
    w = 0; for (i = 0; i < 8; i = i + 1) begin mem[i] = 10 * i; model[i] = 10 * i; end
    repeat (2) @(posedge clk); #1 rst = 0;
    access(1, 5, 66); model[5] = 66; access(0, 5, 0); if (value !== 66) bad = bad + 1; access(0, 2, 0); if (value !== 20) bad = bad + 1; @(posedge clk); #1 show = 0;
    for (i = 0; i < 500; i = i + 1) begin wait_for = 1 + ($urandom % 6); if ($urandom % 2) begin access(1, $urandom % 8, $urandom); model[a[2:0]] = d; end else begin access(0, $urandom % 8, 0); if (value !== model[a[2:0]]) bad = bad + 1; end end
    $display("TESTED %0d WRONG %0d", 502, bad); if (bad) $fatal(1); $finish;
  end
endmodule
