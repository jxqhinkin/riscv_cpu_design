`include "ctrl_signal_def.v"
`include "instruction_def.v"

module ALU(
    input  signed [31:0] A,
    input  signed [31:0] B,
    input  [3:0] ALUOp,
    output zero,
    output reg signed [31:0] ALU_result
);

always @(*) begin
    case (ALUOp)
        `ALUOp_ADD, `ALUOp_ADDI, `ALUOp_JALR, `ALUOp_JAL,`ALUOp_LW ,`ALUOp_SW:
            ALU_result = A + B;
        `ALUOp_SUB,`ALUOp_BEQ,`ALUOp_BNE:
            ALU_result = A - B;
        `ALUOp_AND:
            ALU_result = A & B;
        `ALUOp_OR, `ALUOp_ORI:
            ALU_result = A | B;
        `ALUOp_XOR:
            ALU_result = A ^ B;
        `ALUOp_SRA:
            ALU_result = A >>> B[4:0]; // 算术右移，取B的低5位作为移位量
        `ALUOp_SLL:
            ALU_result = A << B[4:0];           // 逻辑左移
        `ALUOp_SRL:
            ALU_result = A >> B[4:0];           // 逻辑右移

        default:
            ALU_result = 32'd0; 
    endcase
end

assign zero = (ALU_result == 32'd0);

endmodule