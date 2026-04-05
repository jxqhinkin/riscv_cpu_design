`include "ctrl_signal_def.v"
module DM(Addr, WD, clk, DMCtrl, RD);
    input  [11:2] Addr;           // Address (word-aligned, 10-bit)
    input  [31:0] WD;             // Write data
    input         clk;            // Clock signal
    input         DMCtrl;         // Write enable signal
    output reg [31:0] RD;         // Read data output

    reg [31:0] memory[0:1023];    // 1024 words of data memory

    always @(posedge clk) begin
        if (DMCtrl) begin
            memory[Addr] <= WD;  // Write data to memory on clock edge
        end else begin
            RD <= memory[Addr];  // Read data from memory
        end
    end // end always
endmodule