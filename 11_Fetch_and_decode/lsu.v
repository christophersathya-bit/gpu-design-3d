`timescale 1ns/1ps
// Load-store unit: asks memory for one byte, waits for the answer, then says it is finished.
module lsu(input clk, rst, go, store, input [7:0] a, d, output busy, output reg [7:0] value,
           output reg req, output reg we, output reg [7:0] addr, wdata, input ack, input [7:0] rdata);
  assign busy = req;
  always @(posedge clk)
    if (rst) begin req <= 0; we <= 0; value <= 0; addr <= 0; wdata <= 0; end
    else if (go && !req) begin req <= 1; we <= store; addr <= a; wdata <= d; end
    else if (req && ack) begin req <= 0; if (!we) value <= rdata; end
endmodule
