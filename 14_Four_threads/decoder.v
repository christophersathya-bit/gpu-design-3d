`timescale 1ns/1ps
// Splits a 16-bit instruction into its parts and decides what must happen.
module decoder(input [15:0] instr, output [3:0] op, rd, rs, rt, output [7:0] imm,
               output is_alu, is_cmp, is_ldi, is_load, is_store, is_branch, is_mask, is_halt);
  assign {op, rd, rs, rt} = instr;
  assign imm = instr[7:0];
  assign is_alu    = op >= 1 && op <= 3;      // ADD SUB MUL
  assign is_cmp    = op == 4;
  assign is_branch = op == 5;
  assign is_ldi    = op == 6;
  assign is_load   = op == 7;
  assign is_store  = op == 8;
  assign is_mask   = op == 9;                 // IF ELSE END
  assign is_halt   = op == 15;
endmodule
