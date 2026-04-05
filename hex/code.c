ori x23,x0 ,123
ori x24,x0 ,0x678
ori x1 ,x0 ,8
ori x2 ,x0 ,12
ori x3 ,x0 ,0
add x11,x2 ,x1
sub x12,x2 ,x1
addi x13,x2 ,1
or x14,x2 ,x3
and x15,x1 ,x2
xor x19,x2 ,x1
ori x4 ,x0 ,4
sll x7 ,x2 ,x4
ori x15,x0 ,128
srl x6 ,x15,x4
sra x5 ,x15,x4
ori x4 ,x0 ,4
sw x4 ,-4(x1)
sw x2 , 0(x0)
sw x3 , 4(x0)
lw x5 , -8(x1)
sll x5 ,x2 ,x4
_adddi:
addi x3 ,x2 ,1
or x2 ,x3 ,x0
bne x3 ,x5 ,_adddi
addi x29,x0 ,76
addi x27,x0 ,0xab
sw x27,4(x29)
jal x0,_jtest       #pc = pc + {imm[20:1],1'b0} # imm[20:1] = 8,
ori x0 ,x1 ,0
ori x0 ,x1 ,0
ori x0 ,x1 ,0
_jtest:
lw x28,4(x29)
beq     x27, x28, _endline     #beq     x27, x28, 16
ori     x0, x1, 0
ori     x0, x1, 0
ori     x0, x1, 0
_endline:
lw      x30, 4(x29)
