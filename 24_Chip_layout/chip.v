// The same GPU, but the program and the data memory are outside the chip.
module chip #(parameter C = 2, T = 4, WAIT = 2)(input clk, rst, start, input [7:0] threads, output reg done,
    output [8*C-1:0] pc_out, input [16*C-1:0] code_in, output m_we, output [7:0] m_addr, m_wdata, input [7:0] m_rdata);
  wire [C*T-1:0] req, we, ack; wire [8*C*T-1:0] addr, wdata; wire [7:0] rdata;
  reg [C-1:0] go; wire [C-1:0] idle; reg [7:0] first [0:C-1]; reg [T-1:0] on [0:C-1]; reg [7:0] next; reg run;
  arbiter #(C*T, WAIT) arb(clk, rst, req, we, addr, wdata, ack, rdata, m_we, m_addr, m_wdata, m_rdata);
  genvar c;
  generate for (c = 0; c < C; c = c + 1) begin : cores
    core #(T) u(clk, rst, go[c], first[c], on[c], idle[c], pc_out[8*c +: 8], code_in[16*c +: 16],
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
