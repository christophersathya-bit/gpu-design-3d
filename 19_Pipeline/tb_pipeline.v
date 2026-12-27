`timescale 1ns/1ps
module tb_pipeline;
  reg clk = 0, rst = 1; always #5 clk = ~clk; integer i, n = 0, bad = 0;
  reg [15:0] prog [0:255]; wire [7:0] ps, pp; wire [1:0] step; wire ds, dp; integer ns = 0, np = 0;
  slow3 s(clk, rst, prog[ps], ps, step, 8'd8, ds); pipe3 p(clk, rst, prog[pp], pp, 8'd8, dp);
  always @(negedge clk) if (!rst && !(ds && dp)) begin
    $display("T sdone=%0d spc=%0d sstep=%0d pdone=%0d ppc=%0d v1=%0d v2=%0d", ds, ps, step, dp, pp, p.v1, p.v2); if (!ds) ns = ns + 1; if (!dp) np = np + 1; end
  initial begin for (i = 0; i < 256; i = i + 1) prog[i] = 0;
    prog[0] = 16'h1123;
    prog[1] = 16'h2412;
    prog[2] = 16'h3541;
    prog[3] = 16'h1655;
    prog[4] = 16'h1789;
    prog[5] = 16'h2876;
    prog[6] = 16'h3922;
    prog[7] = 16'h1a91;
    repeat (2) @(posedge clk); #1 rst = 0; wait (ds && dp); @(negedge clk);
    for (i = 0; i < 16; i = i + 1) if (s.r[i] !== p.r[i]) bad = bad + 1;
    $display("SLOW %0d PIPE %0d", ns, np);
    $display("TESTED %0d WRONG %0d", 16, bad); if (bad) $fatal(1); $finish;
  end
endmodule
