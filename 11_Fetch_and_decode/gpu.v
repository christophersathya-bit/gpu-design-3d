`timescale 1ns/1ps
// The whole compute GPU: a dispatcher, C cores of T threads, one arbiter and one memory.
module gpu #(parameter C = 2, T = 4, WAIT = 2)(input clk, rst, start, input [7:0] threads, output reg done);
  reg [15:0] prog [0:255]; reg [7:0] mem [0:255];
  integer k; initial for (k = 0; k < 256; k = k + 1) begin prog[k] = 0; mem[k] = 0; end
  wire [C*T-1:0] req, we, ack; wire [8*C*T-1:0] addr, wdata; wire [7:0] rdata, m_addr, m_wdata; wire m_we;
  reg [C-1:0] go; wire [C-1:0] idle; reg [7:0] first [0:C-1]; reg [T-1:0] on [0:C-1]; reg [7:0] next; reg run;
  arbiter #(C*T, WAIT) arb(clk, rst, req, we, addr, wdata, ack, rdata, m_we, m_addr, m_wdata, mem[m_addr]);
  always @(posedge clk) if (m_we) mem[m_addr] <= m_wdata;
  genvar c;
  generate for (c = 0; c < C; c = c + 1) begin : cores
    wire [7:0] pc;
    core #(T) u(clk, rst, go[c], first[c], on[c], idle[c], pc, prog[pc],
                req[T*c +: T], we[T*c +: T], addr[8*T*c +: 8*T], wdata[8*T*c +: 8*T], ack[T*c +: T], rdata);
  end endgenerate
  integer i, j; reg given; reg [7:0] left;
  always @(posedge clk)                         // dispatcher: give the next group of threads to a free core
    if (rst) begin go <= 0; next <= 0; run <= 0; done <= 0; for (i = 0; i < C; i = i + 1) begin first[i] <= 0; on[i] <= 0; end end
    else begin
      go <= 0; given = 0; left = threads - next;
      if (start) begin run <= 1; next <= 0; done <= 0; end
      else if (run) begin
        for (i = 0; i < C; i = i + 1)
          if (!given && next < threads && idle[i] && !go[i]) begin
            given = 1; go[i] <= 1; first[i] <= next; next <= next + T;
            for (j = 0; j < T; j = j + 1) on[i][j] <= j < left;
          end
        if (next >= threads && &idle && go == 0) begin run <= 0; done <= 1; end
      end
    end
endmodule
