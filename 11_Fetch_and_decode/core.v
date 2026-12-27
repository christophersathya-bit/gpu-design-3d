`timescale 1ns/1ps
// One GPU core: T threads run the same instruction together (SIMT).
module core #(parameter T = 4)(input clk, rst, start, input [7:0] first, input [T-1:0] on, output done,
    output reg [7:0] pc, input [15:0] code,
    output [T-1:0] req, we, output [8*T-1:0] addr, wdata, input [T-1:0] ack, input [7:0] rdata);
  localparam IDLE = 0, FETCH = 1, DECODE = 2, EXECUTE = 3, MEMORY = 4, WRITE = 5;
  reg [2:0] state; reg [15:0] instr;
  reg [T-1:0] mask, outer, taken;            // which threads are active
  wire [3:0] op, rd, rs, rt; wire [7:0] imm;
  wire is_alu, is_cmp, is_ldi, is_load, is_store, is_branch, is_mask, is_halt;
  decoder dec(instr, op, rd, rs, rt, imm, is_alu, is_cmp, is_ldi, is_load, is_store, is_branch, is_mask, is_halt);
  assign done = state == IDLE;
  wire [T-1:0] busy, hit, test;
  genvar i;
  generate for (i = 0; i < T; i = i + 1) begin : lane
    reg [7:0] r [0:15]; reg [2:0] flags; reg [7:0] y;
    wire [7:0] a = r[rs], b = r[rt]; wire [7:0] loaded;
    integer k; initial begin flags = 0; y = 0; for (k = 0; k < 16; k = k + 1) r[k] = 0; end
    assign hit[i]  = |(flags & rd[2:0]);     // branch condition
    assign test[i] = |(flags & rs[2:0]);     // IF condition
    lsu u(clk, rst, state == EXECUTE && mask[i] && (is_load || is_store), is_store, a, b, busy[i], loaded,
          req[i], we[i], addr[8*i +: 8], wdata[8*i +: 8], ack[i], rdata);
    always @(posedge clk)
      if (state == IDLE && start) r[15] <= first + i;            // every thread knows its own number
      else if (state == EXECUTE) begin
        y <= op == 1 ? a + b : op == 2 ? a - b : op == 3 ? a * b : imm;
        if (is_cmp && mask[i]) flags <= {a > b, a == b, a < b};
      end
      else if (state == WRITE && mask[i] && (is_alu || is_ldi || is_load)) r[rd] <= is_load ? loaded : y;
  end endgenerate
  always @(posedge clk)
    if (rst) begin state <= IDLE; pc <= 0; mask <= 0; outer <= 0; taken <= 0; instr <= 0; end
    else case (state)
      IDLE:    if (start) begin pc <= 0; mask <= on; outer <= on; state <= FETCH; end
      FETCH:   begin instr <= code; state <= DECODE; end
      DECODE:  state <= EXECUTE;
      EXECUTE: state <= (is_load || is_store) ? MEMORY : WRITE;
      MEMORY:  if (busy == 0) state <= WRITE;
      default: begin
        pc <= (is_branch && |(hit & mask)) ? imm : pc + 1;
        if (is_mask) case (rd)
          0:       begin outer <= mask; taken <= mask & test; mask <= mask & test; end   // IF
          1:       mask <= outer & ~taken;                                               // ELSE
          default: mask <= outer;                                                        // END
        endcase
        state <= is_halt ? IDLE : FETCH;
      end
    endcase
endmodule
