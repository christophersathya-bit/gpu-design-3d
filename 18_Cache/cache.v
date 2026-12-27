`timescale 1ns/1ps
// A small direct-mapped read cache: 4 lines of 4 bytes in front of a slow memory.
module cache #(parameter WAIT = 8)(input clk, rst, req, input [7:0] addr, output reg ready, output reg hit, output reg [7:0] data);
  reg [7:0] mem [0:255]; reg [7:0] store [0:15]; reg [3:0] tag [0:3]; reg [3:0] valid; reg [3:0] count; reg busy;
  wire [1:0] line = addr[3:2], word = addr[1:0]; wire [3:0] t = addr[7:4];
  integer k; initial for (k = 0; k < 256; k = k + 1) mem[k] = k * 3;
  wire found = valid[line] && tag[line] == t;
  always @(posedge clk)
    if (rst) begin valid <= 0; ready <= 0; hit <= 0; busy <= 0; count <= 0; data <= 0; end
    else begin
      ready <= 0;
      if (req && !busy && !ready) begin
        if (found) begin ready <= 1; hit <= 1; data <= store[{line, word}]; end        // fast
        else begin busy <= 1; count <= WAIT - 1; end                                   // slow
      end
      else if (busy && count != 0) count <= count - 1;
      else if (busy) begin                                                             // bring the whole line
        for (k = 0; k < 4; k = k + 1) store[{line, k[1:0]}] <= mem[{addr[7:2], k[1:0]}];
        tag[line] <= t; valid[line] <= 1; data <= mem[addr]; ready <= 1; hit <= 0; busy <= 0;
      end
    end
endmodule
