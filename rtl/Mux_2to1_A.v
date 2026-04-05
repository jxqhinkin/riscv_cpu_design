`include "ctrl_signal_def.v"
module MUX_2to1(A,X,Y,control,out);

// 临时寄存器A中的内容
input [31:0] X;
// 预留输入
input [4:0] Y;
// 选择控制信号
input control;
// 输出选择结果
output [31:0] out;

assign out = (control == 1'b0 ? X : {27'b0,Y[4:0]});

endmodule