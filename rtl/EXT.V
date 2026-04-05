`include "ctrl_signal_def.v"
module EXT(imm_in, ExtSel, imm_out);
    input  [11:0] imm_in;         // 12-bit immediate input
    input         ExtSel;         // Extension selection signal
    output reg [31:0] imm_out;    // 32-bit extended immediate output

    always @(imm_in or ExtSel) begin
        case(ExtSel)
            `ExtSel_ZERO  : imm_out = {20'b0, imm_in[11:0]}; // Zero extension
            `ExtSel_SIGNED: imm_out = {imm_in[11] ? 20'hfffff : 20'h00000, imm_in[11:0]}; // Sign extension
            default       : imm_out = 32'b0;
        endcase
    end
endmodule