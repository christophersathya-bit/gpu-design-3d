`timescale 1ns/1ps
module tb_decoder;
  reg clk = 0, rst = 1; always #5 clk = ~clk; integer i, n = 0, bad = 0;
  reg [15:0] code [0:10]; reg [15:0] c; wire [3:0] op, rd, rs, rt; wire [7:0] imm; wire a, m, l, ld, st, br, mk, h;
  decoder dut(c, op, rd, rs, rt, imm, a, m, l, ld, st, br, mk, h);
  initial begin
    code[0] = 16'h1312;
    code[1] = 16'h2512;
    code[2] = 16'h3412;
    code[3] = 16'h4012;
    code[4] = 16'h610b;
    code[5] = 16'h72f0;
    code[6] = 16'h8035;
    code[7] = 16'h9010;
    code[8] = 16'h5404;
    code[9] = 16'h0000;
    code[10] = 16'hf000;
    for (i = 0; i < 11; i = i + 1) begin c = code[i]; #1;
      $display("T pc=%0d code=%0d op=%0d rd=%0d rs=%0d rt=%0d imm=%0d alu=%0d cmp=%0d ldi=%0d load=%0d store=%0d branch=%0d mask=%0d halt=%0d", i, c, op, rd, rs, rt, imm, a, m, l, ld, st, br, mk, h); end
    for (i = 0; i < 65536; i = i + 1) begin c = i; #1;
      if ({op, rd, rs, rt} !== c || imm !== c[7:0]) bad = bad + 1;
      if (a + m + l + ld + st + br + mk + h != ((c[15:12] >= 1 && c[15:12] <= 9) || c[15:12] == 15)) bad = bad + 1; end
    $display("TESTED %0d WRONG %0d", 65536, bad); if (bad) $fatal(1); $finish;
  end
endmodule
