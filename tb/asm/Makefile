clean:
	@rm -f f1.hex f1.asm f1.out f1.out.reloc f1.bin

f1: f1.s
	@riscv64-unknown-elf-as -march=rv32i -mabi=ilp32 -o f1.out f1.s
	@riscv64-unknown-elf-ld -melf32lriscv -Ttext 0x00000000 -e 0x00000000 -o f1.out.reloc f1.out
	@riscv64-unknown-elf-objcopy -O binary -j .text f1.out.reloc f1.bin
	@riscv64-unknown-elf-objdump -D -S -l -F -Mno-aliases f1.out.reloc > f1.asm
	@od -An -v -tx4 -w4 f1.bin | tr -s ' ' '\n' > f1.hex
	@rm f1.out f1.out.reloc f1.bin
