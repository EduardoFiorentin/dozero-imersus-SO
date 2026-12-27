CC = gcc 
AS = nasm 
LD = ld 

CFLAGS = -m32 -ffreestanding
LDFLAGS = -m elf_i386

build: ./build/os.img

./build/boot.bin: ./boot/bootloader.asm
	$(AS) -f bin ./boot/bootloader.asm -o ./build/boot.bin

./build/kernel_entry.o: ./kernel/src/kernel_entry.asm
	$(AS) -f elf32 ./kernel/src/kernel_entry.asm -o ./build/kernel_entry.o

./build/vga_putchar.o: ./kernel/drivers/vga_putchar.asm
	$(AS) -f elf32 ./kernel/drivers/vga_putchar.asm -o ./build/vga_putchar.o

./build/outb.o: ./kernel/drivers/outb.asm
	$(AS) -f elf32 ./kernel/drivers/outb.asm -o ./build/outb.o

./build/inb.o: ./kernel/drivers/inb.asm
	$(AS) -f elf32 ./kernel/drivers/inb.asm -o ./build/inb.o

./build/kshell.o: ./kernel/shell/kshell.c
	$(CC) $(CFLAGS) -c ./kernel/shell/kshell.c -o ./build/kshell.o

./build/kstdio.o: ./kernel/lib/src/kstdio.c
	$(CC) $(CFLAGS) -c ./kernel/lib/src/kstdio.c -o ./build/kstdio.o

./build/tty.o: ./kernel/tty/tty.c
	$(CC) $(CFLAGS) -c ./kernel/tty/tty.c -o ./build/tty.o

./build/init.o: ./kernel/init/init.c
	$(CC) $(CFLAGS) -c ./kernel/init/init.c -o ./build/init.o

./build/fs.o: ./kernel/fs/fs.c
	$(CC) $(CFLAGS) -c ./kernel/fs/fs.c -o ./build/fs.o

./build/proc.o: ./kernel/proc/proc.c
	$(CC) $(CFLAGS) -c ./kernel/proc/proc.c -o ./build/proc.o

./build/vga.o: ./kernel/drivers/vga.c
	$(CC) $(CFLAGS) -c ./kernel/drivers/vga.c -o ./build/vga.o

./build/kernel.o: ./kernel/src/kernel.c 
	$(CC) $(CFLAGS) -c ./kernel/src/kernel.c -o ./build/kernel.o

./build/kernel.elf: ./build/kernel_entry.o ./build/kernel.o ./build/vga_putchar.o ./build/tty.o ./build/kstdio.o ./build/init.o ./build/proc.o ./build/fs.o ./build/inb.o ./build/outb.o ./build/vga.o ./build/kshell.o linker.ld
	$(LD) $(LDFLAGS) -T linker.ld ./build/kernel_entry.o ./build/kernel.o ./build/vga_putchar.o ./build/tty.o ./build/kstdio.o ./build/init.o ./build/proc.o ./build/fs.o ./build/inb.o ./build/outb.o ./build/vga.o ./build/kshell.o -o ./build/kernel.elf

./build/kernel.bin: ./build/kernel.elf
	objcopy -O binary ./build/kernel.elf ./build/kernel.bin

./build/os.img: ./build/boot.bin ./build/kernel.bin
	cat ./build/boot.bin ./build/kernel.bin > ./build/os.img


clean:
	rm ./build/*.o ./build/*.bin ./build/*.img ./build/*.elf

run:
	qemu-system-i386 -drive format=raw,file=./build/os.img

