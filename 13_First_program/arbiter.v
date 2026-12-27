`timescale 1ns/1ps
// Many threads, one memory port: serves one request at a time, taking turns.
module arbiter #(parameter N = 4, WAIT = 2)(input clk, rst, input [N-1:0] req, we, input [8*N-1:0] addr, wdata,
    output reg [N-1:0] ack, output reg [7:0] rdata, output reg m_we, output reg [7:0] m_addr, m_wdata, input [7:0] m_rdata);
  reg active; reg [7:0] who, last, count; integer k; reg found; reg [7:0] pick;
  always @* begin                              // the next one after the last one served
    found = 0; pick = 0;
    for (k = 1; k <= N; k = k + 1)
      if (!found && req[(last + k) % N] && !ack[(last + k) % N]) begin found = 1; pick = (last + k) % N; end
  end
  always @(posedge clk)
    if (rst) begin active <= 0; ack <= 0; last <= N - 1; who <= 0; count <= 0; m_we <= 0; m_addr <= 0; m_wdata <= 0; rdata <= 0; end
    else begin
      ack <= 0; m_we <= 0;
      if (!active) begin
        if (found) begin active <= 1; who <= pick; count <= WAIT - 1; m_addr <= addr[8*pick +: 8]; m_wdata <= wdata[8*pick +: 8]; m_we <= we[pick]; end
      end
      else if (count != 0) count <= count - 1;
      else begin rdata <= m_rdata; ack[who] <= 1; last <= who; active <= 0; end
    end
endmodule
