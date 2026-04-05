`include "ctrl_signal_def.v"
module Flopr(clk, rst, in_data, out_data);
    input        clk;             // Clock signal
    input        rst;             // Reset signal (active high)
    input  [31:0] in_data;        // Input data
    output reg [31:0] out_data;   // Registered output data

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            out_data <= 0;        // Reset to 0 when reset is active
        end else begin
            out_data <= in_data;  // Latch input data on clock edge
        end
    end
endmodule