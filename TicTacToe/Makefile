

run: main.elf
	qemu-arm main.elf

debug: main.elf
	qemu-arm -g 1234 main.elf

main.elf: main.o
	arm-linux-gnueabi-gcc -g -nostdlib -static -o main.elf main.o

main.o: main.s
	arm-linux-gnueabi-as -g -o main.o main.s

clean:
	rm main.elf main.o

gdb:
	gdb-multiarch main.elf -ex "target remote localhost:1234"


