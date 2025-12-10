
f1.out.reloc:     file format elf32-littleriscv


Disassembly of section .text:

00000000 <main> (File Offset: 0x1000):
main_loop():
   0:	008000ef          	jal	ra,8 <f1_sequence> (File Offset: 0x1008)
   4:	ffdff06f          	jal	zero,0 <main> (File Offset: 0x1000)

00000008 <f1_sequence> (File Offset: 0x1008):
f1_sequence():
   8:	00100513          	addi	a0,zero,1
   c:	0ff00313          	addi	t1,zero,255

00000010 <seq_loop> (File Offset: 0x1010):
seq_loop():
  10:	020000ef          	jal	ra,30 <delay> (File Offset: 0x1030)
  14:	00650863          	beq	a0,t1,24 <seq_done> (File Offset: 0x1024)
  18:	00a502b3          	add	t0,a0,a0
  1c:	00128513          	addi	a0,t0,1
  20:	ff1ff06f          	jal	zero,10 <seq_loop> (File Offset: 0x1010)

00000024 <seq_done> (File Offset: 0x1024):
seq_done():
  24:	00000513          	addi	a0,zero,0
  28:	008000ef          	jal	ra,30 <delay> (File Offset: 0x1030)
  2c:	00008067          	jalr	zero,0(ra)

00000030 <delay> (File Offset: 0x1030):
delay():
  30:	1f400393          	addi	t2,zero,500

00000034 <delay_loop> (File Offset: 0x1034):
delay_loop():
  34:	fff38393          	addi	t2,t2,-1
  38:	fe039ee3          	bne	t2,zero,34 <delay_loop> (File Offset: 0x1034)
  3c:	00008067          	jalr	zero,0(ra)

Disassembly of section .riscv.attributes:

00000000 <.riscv.attributes> (File Offset: 0x1040):
   0:	1941                	.2byte	0x1941
   2:	0000                	.2byte	0x0
   4:	7200                	.2byte	0x7200
   6:	7369                	.2byte	0x7369
   8:	01007663          	bgeu	zero,a6,14 <seq_loop+0x4> (File Offset: 0x1054)
   c:	0000000f          	fence	unknown,unknown
  10:	7205                	.2byte	0x7205
  12:	3376                	.2byte	0x3376
  14:	6932                	.2byte	0x6932
  16:	7032                	.2byte	0x7032
  18:	0030                	.2byte	0x30
