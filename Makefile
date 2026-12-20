CC = gcc 
AS = nasm 
LD = ld 

CFLAGS = -m32 -ffreestanding
LDFLAGS = -m elf_i386

build: os.img

boot.bin: bootloader.asm
	$(AS) -f bin bootloader.asm -o boot.bin

kernel_entry.o: kernel_entry.asm
	$(AS) -f elf32 kernel_entry.asm -o kernel_entry.o

print_char.o: print_char.asm
	$(AS) -f elf32 print_char.asm -o print_char.o

kernel.o: kernel.c 
	$(CC) $(CFLAGS) -c kernel.c -o kernel.o

kernel.elf: kernel_entry.o kernel.o print_char.o linker.ld
	$(LD) $(LDFLAGS) -T linker.ld kernel_entry.o kernel.o print_char.o -o kernel.elf

kernel.bin: kernel.elf
	objcopy -O binary kernel.elf kernel.bin

os.img: boot.bin kernel.bin
	cat boot.bin kernel.bin > os.img


clean:
	rm *.o *.bin *.img *.elf

run:
	qemu-system-i386 -drive format=raw,file=os.img

