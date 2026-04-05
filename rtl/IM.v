`timescale 1ns / 1ps

////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 2024/10/26 09:28:20
// Design Name:
// Module Name: IM
// Project Name:
// Target Devices:
// Tool Versions:
// Description:
//
// Dependencies:
//
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
//
////////////////////////////////////////////////////////

`include "ctrl_signal_def.v"
module IM(InsMemRW, addr, Ins);
    input          InsMemRW;      // Instruction Memory Read/Write Enable
    input  [11:2]  addr;          // Address (word-aligned, 10-bit)
    output reg [31:0] Ins;        // Instruction output

    reg [31:0] memory[0:1023];    // 1024 words of instruction memory

    always @(addr or InsMemRW) begin
        if (InsMemRW) begin
            Ins <= memory[addr];  // Read instruction from memory
        end
    end
endmodule