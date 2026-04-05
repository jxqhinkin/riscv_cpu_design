`timescale 1ns / 1ps

`include "ctrl_signal_def.v"
`include "instruction_def.v"
module ControlUnit(
    input rst,                ///!
    input clk,                ///!
    input zero,               //APU OUTPUT 
    input [6:0] opcode,       //instruction [6:0] -->                   (op)
    input [6:0] Funct7,       //?INSTRUCTION 7,5[30]                    funct7 & funct3 共同决定具体操作类型(如 add/sub)
    input [2:0] Funct3,       //?INSTRUCTION [14:12]3                   funct7 & funct3 共同决定具体操作类型(如 add/sub)
    output reg PCWrite,       //Program Counter write                   (PCWrite)
    output reg InsMemRW,      //?INSTRUCTION MEMORY 指令存储器（读1写0？）(MemRrite)
    output reg IRWrite,       //指令寄存器                               (IRWRITE)
    output reg RFWrite,       //reg file write                          (regwrite)
    output reg DMCtrl,        //Data memory CONTROL 数据存储器控制
    output reg ExtSel,        //控制扩展方式选择（ImmSrc的子集）          
    output reg ALUSrcA,       //ALU 
    output reg [1:0] ALUSrcB, //ALU
    output reg [1:0] RegSel,  //REG SELECT 选择写入寄存器堆的目标寄存器地址（即 WriteReg 来自哪个字段）
    output reg [1:0] NPCOp,   //Next PC OPERATION 选择下一条指令地址（Next PC）的计算方式
    output reg [1:0] WDSel,   //Write Data Select选择写回寄存器堆的数据来源(resultsrc1:0)
    output reg [3:0] ALUOp    //ALU操作信号 
    //12条输出
);
/*
WDSel_ALU（2'b00）：来自 ALU 计算结果（适用于 R 型、I 型算术逻辑指令）

WDSel_MEM（2'b01）：来自数据存储器读出数据（适用于 lw）

WDSel_PC4（2'b10）：来自 PC + 4（适用于 jal / jalr 保存返回地址）

WDSel_EXT（2'b11）：来自扩展单元（罕见，一般不需要）

典型用法：在 WB 级，根据指令类型选择正确的写回数据，送入寄存器堆的 WriteData 端口。


//DMCtrl

DMctrl_RD = 1'b0 → 表示读数据存储器（用于 lw 指令）

DMctrl_WR = 1'b1 → 表示写数据存储器（用于 sw 指令）

//input [2:0] Funct3, 
funct3 = 000 表示 add 或 sub（由 funct7 进一步区分）

funct3 = 111 表示 and

funct3 = 110 表示 or

funct3 = 100 表示 xor

funct7（7 位）：进一步细化操作。例如当 funct3 = 000 时：

funct7 = 0000000 → add

funct7 = 0100000 → sub
*/

// 状态编码（简单多周期 FSM）
localparam S_IF   = 4'd0;
localparam S_ID   = 4'd1;
localparam S_EX_R = 4'd2;
localparam S_EX_I = 4'd3;
localparam S_EX_MEM=4'd4; // address calculation for LW/SW
localparam S_MEM  = 4'd5; // memory access
localparam S_WB   = 4'd6; // write back for regs
localparam S_EX_BR= 4'd7; // branch execute
localparam S_EX_J  = 4'd8; // jal/jalr execute
localparam S_WB_J  = 4'd9; // jal/jalr writeback

reg [3:0] state, next_state;

// state register
always @(posedge clk or posedge rst) begin
    if (rst) begin
        state <= S_IF;
    end else begin
        state <= next_state;
    end
end

// default outputs
always @(*) begin
    // defaults (safe values)
    PCWrite  = 1'b0;
    InsMemRW = 1'b0;
    IRWrite  = 1'b0;
    RFWrite  = 1'b0;
    DMCtrl   = `DMCtrl_RD; // default read
    ExtSel   = `ExtSel_SIGNED;
    ALUSrcA  = `ALUSrcA_A;
    ALUSrcB  = `ALUSrcB_B;
    RegSel   = `RegSel_rd;
    NPCOp    = `NPC_PC;
    WDSel    = `WDSel_FromALU;
    ALUOp    = `ALUOp_ADD;

    case (state)
        // Instruction Fetch
        S_IF: begin
            PCWrite  = 1'b1;
            InsMemRW = 1'b1; // enable IM read (IM reads when InsMemRW == 1)
            IRWrite  = 1'b1; // latch instruction into IR
            NPCOp    = `NPC_PC;
        end

        // Instruction Decode
        S_ID: begin
            // prepare for next stage by decoding opcode
            // defaults are fine; next_state logic chooses path
        end

        // R-type execute
        S_EX_R: begin
            ALUSrcA = `ALUSrcA_A;
            ALUSrcB = `ALUSrcB_B; // use register rs2
            RegSel  = `RegSel_rd;
            WDSel   = `WDSel_FromALU;

            // decide ALUOp by funct fields
            case (Funct3)
                3'b000: begin
                    if (Funct7 == 7'b0000000)
                        ALUOp = `ALUOp_ADD;//yes
                    else if (Funct7 == 7'b0100000)
                        ALUOp = `ALUOp_SUB;//yes
                    else
                        ALUOp = `ALUOp_ADD;//？
                end
                3'b111: ALUOp = `ALUOp_AND;//
                3'b110: ALUOp = `ALUOp_OR;//
                3'b100: ALUOp = `ALUOp_XOR;//yes
                3'b001: ALUOp = `ALUOp_SLL;//?  lh,slli,bne
                3'b101: begin
                    if (Funct7 == 7'b0000000)
                        ALUOp = `ALUOp_SRL;
                    else
                        ALUOp = `ALUOp_SRA;
                end
                default: ALUOp = `ALUOp_ADD;
            endcase
        end

        // I-type execute (addi, ori)
        S_EX_I: begin
            ALUSrcA = `ALUSrcA_A;
            ALUSrcB = `ALUSrcB_Imm;
            ExtSel  = `ExtSel_SIGNED;
            RegSel  = `RegSel_rd;
            WDSel   = `WDSel_FromALU;

            // funct3 selects addi or ori
            if (Funct3 == 3'b000) begin
                ALUOp = `ALUOp_ADDI; // add immediate
            end else if (Funct3 == 3'b110) begin
                ALUOp = `ALUOp_ORI;  // ori
            end else begin
                ALUOp = `ALUOp_ADD;//yes
            end
        end

        // address calculation for LW/SW
        S_EX_MEM: begin
            ALUSrcA = `ALUSrcA_A;
            ALUSrcB = `ALUSrcB_Imm; // use immediate offset
            ExtSel  = `ExtSel_SIGNED;
            // ALU used for address calc
            ALUOp = `ALUOp_LW; // ADD-like operation (ALU will sum A+B)
        end

        // memory access (LW read or SW write)
        S_MEM: begin
            // For store: write enable; For load: read path then WB
            if (opcode == `INSTR_SW_OP) begin
                DMCtrl = `DMCtrl_WR; // write
            end else begin
                DMCtrl = `DMCtrl_RD; // read
            end
        end

        // Write back (for register-writing instructions: R/I/LW/JAL/JALR)
        S_WB: begin
            RFWrite = 1'b1;
            RegSel  = `RegSel_rd;
            // if this writeback follows a LW, choose MEM as source
            if (opcode == `INSTR_LW_OP) begin
                WDSel = `WDSel_FromMEM;
            end else begin
                WDSel = `WDSel_FromALU; // ALU result
            end
        end

        // Branch execute
        S_EX_BR: begin
            ALUSrcA = `ALUSrcA_A;
            ALUSrcB = `ALUSrcB_Offset; // use branch offset
            ALUOp   = `ALUOp_SUB; // compare
            // if condition satisfied, update PC
            if ((opcode == `INSTR_BTYPE_OP) && ((Funct3 == 3'b000 && zero == 1'b1) || (Funct3 == 3'b001 && zero == 1'b0))) begin
                PCWrite = 1'b1;
                NPCOp   = `NPC_Offset12;
            end
        end

        // JAL / JALR execute
        S_EX_J: begin
            // prepare PC update
            PCWrite = 1'b1;
            if (opcode == `INSTR_JAL_OP) begin
                NPCOp = `NPC_Offset20;
            end else if (opcode == `INSTR_JALR_OP) begin
                NPCOp = `NPC_rs;
            end
        end

        // Writeback for JAL/JALR (write PC+4 to rd)
        S_WB_J: begin
            RFWrite = 1'b1;
            RegSel  = `RegSel_rd; // write to rd field
            WDSel   = `WDSel_FromPC;
        end

        default: begin
            // keep defaults
        end
    endcase
end

// next state logic (combinational)
always @(*) begin
    next_state = S_IF;
    case (state)
        S_IF: begin
            next_state = S_ID;
        end
        S_ID: begin
            case (opcode)
                `INSTR_RTYPE_OP: next_state = S_EX_R;
                `INSTR_ITYPE_OP: next_state = S_EX_I;
                `INSTR_LW_OP:    next_state = S_EX_MEM;
                `INSTR_SW_OP:    next_state = S_EX_MEM;
                `INSTR_BTYPE_OP: next_state = S_EX_BR;
                `INSTR_JAL_OP:   next_state = S_EX_J;
                `INSTR_JALR_OP:  next_state = S_EX_J;
                default:         next_state = S_IF;
            endcase
        end
        S_EX_R: begin
            next_state = S_WB; // result -> write back
        end
        S_EX_I: begin
            next_state = S_WB;
        end
        S_EX_MEM: begin
            // go to memory access
            next_state = S_MEM;
        end
        S_MEM: begin
            if (opcode == `INSTR_LW_OP)
                next_state = S_WB; // load then write back
            else
                next_state = S_IF; // store done, next instruction
        end
        S_WB: begin
            next_state = S_IF;
        end
        S_EX_BR: begin
            // branch either updates PC (already set) or falls through, then fetch
            next_state = S_IF;
        end
        S_EX_J: begin
            // after PC updated, writeback PC+4
            next_state = S_WB_J;
        end
        S_WB_J: begin
            next_state = S_IF;
        end
        default: next_state = S_IF;
    endcase
end

endmodule