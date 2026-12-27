`timescale 1ns/1ps
module tb_regfile;
  reg clk = 0, we = 0, use_alu = 0; reg [3:0] wa = 0, ra = 0, rb = 0; reg [7:0] imm = 0; reg [1:0] op = 0;
  wire [7:0] a, b, y; wire [7:0] wd = use_alu ? y : imm;
  regfile dut(clk, we, wa, ra, rb, wd, a, b);
  alu4 alu(a[3:0], b[3:0], op, y);
  always #5 clk = ~clk;
  reg [7:0] model [0:15]; integer i, bad = 0;
  task tick(input w, input u, input [3:0] d, s, t, input [7:0] v, input [1:0] o);
    reg [7:0] stored; begin
      @(negedge clk); we = w; use_alu = u; wa = d; ra = s; rb = t; imm = v; op = o; #1 stored = wd;
      @(posedge clk); #1;
      $display("T we=%0d alu=%0d wa=%0d wd=%0d ra=%0d rb=%0d op=%0d a=%0d b=%0d", w, u, d, stored, s, t, o, a, b);
    end endtask
  initial begin
    tick(1, 0, 1, 0, 0, 11, 0);  tick(1, 0, 2, 0, 0, 6, 0);
    tick(1, 1, 3, 1, 2, 0, 0);   tick(1, 1, 4, 1, 2, 0, 2);  tick(1, 1, 5, 1, 2, 0, 1);  tick(0, 0, 6, 1, 2, 99, 0);
    if (dut.r[3] !== 17 || dut.r[4] !== 66 || dut.r[5] !== 5 || dut.r[6] !== 0) bad = bad + 1;
    use_alu = 0; for (i = 0; i < 16; i = i + 1) model[i] = dut.r[i];
    for (i = 0; i < 2000; i = i + 1) begin
      @(negedge clk); we = $random; wa = $random; ra = $random; rb = $random; imm = $random; #1;
      if (a !== model[ra] || b !== model[rb]) bad = bad + 1;
      @(posedge clk); if (we) model[wa] = imm;
    end
    $display("TESTED 2000 WRONG %0d", bad); if (bad) $fatal(1); $finish;
  end
endmodule
