`include "global_def.v"
`include "ctrl_signal_def.v"

module RF(
    input [4:0] RR1,        // 读取寄存器1地址
    input [4:0] RR2,        // 读取寄存器2地址
    input [4:0] WR,         // 写入寄存器地址
    input [31:0] WD,        // 写入数据
    input RFWrite,          // 寄存器写使能信号
    input clk,              // 时钟信号
    output [31:0] RD1,      // 读取寄存器1数据
    output [31:0] RD2       // 读取寄存器2数据
);

reg [31:0] register [0:31]; // 32个32位通用寄存器

// X0寄存器硬件强制置0，对X0的任何写入都会被忽略
always @(clk) begin
    register[0] = 32'h0;
end

// 时钟上升沿触发写操作
always @(posedge clk) begin
    // 写使能有效 且 写地址非0时，才写入数据到目标寄存器
    if ((WR != 0) && (RFWrite == 1)) begin
        register[WR] <= WD;
        `ifdef DEBUG
            // 定义DEBUG宏时，打印所有寄存器当前值（用于仿真调试）
            $display("R[00-07]=%8X %8X %8X %8X %8X %8X %8X %8X", 0, register[1], register[2], register[3], register[4], register[5], register[6], register[7]);
            $display("R[08-15]=%8X %8X %8X %8X %8X %8X %8X %8X", register[8], register[9], register[10], register[11], register[12], register[13], register[14], register[15]);
            $display("R[16-23]=%8X %8X %8X %8X %8X %8X %8X %8X", register[16], register[17], register[18], register[19], register[20], register[21], register[22], register[23]);
            $display("R[24-31]=%8X %8X %8X %8X %8X %8X %8X %8X", register[24], register[25], register[26], register[27], register[28], register[29], register[30], register[31]);
        `endif
    end
end

// 组合逻辑实现读操作，地址变化立即输出数据
assign RD1 = register[RR1];
assign RD2 = register[RR2];

endmodule