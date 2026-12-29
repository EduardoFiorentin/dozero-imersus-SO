CC = gcc
AS = nasm
LD = ld

CFLAGS = -m32 -ffreestanding
LDFLAGS = -m elf_i386

# Adicione aqui os nomes dos arquivos do kernel, com extensão e sem caminho.
# Mantenha kernel_entry.asm em primeiro para que o kernel inicie no endereço correto.
SOURCES := kernel_entry.asm kernel.c
SOURCES += vga_putchar.asm tty.c kstdio.c
SOURCES += init.c proc.c fs.c
SOURCES += inb.asm outb.asm vga.c
SOURCES += kshell.c command.c commandlist.c 
SOURCES += interpreter.c tokens.c kstring.c
SOURCES += keyboard.c

KERNEL_DIRS := $(shell find kernel -type d)
vpath %.c $(KERNEL_DIRS)
vpath %.asm $(KERNEL_DIRS)

objects = $(addprefix build/,$(addsuffix .o,$(basename $(1))))
OBJECTS := $(call objects,$(SOURCES))

.PHONY: build clean run

build: build/os.img

build/:
	mkdir -p $@

build/boot.bin: boot/bootloader.asm | build/
	$(AS) -f bin $< -o $@

$(call objects,$(filter %.asm,$(SOURCES))): build/%.o: %.asm | build/
	$(AS) -f elf32 $< -o $@

$(call objects,$(filter %.c,$(SOURCES))): build/%.o: %.c | build/
	$(CC) $(CFLAGS) -c $< -o $@

build/kernel.elf: $(OBJECTS) linker.ld Makefile
	$(LD) $(LDFLAGS) -T linker.ld $(OBJECTS) -o $@

build/kernel.bin: build/kernel.elf
	objcopy -O binary $< $@

build/os.img: build/boot.bin build/kernel.bin
	cat $^ > $@

clean:
	rm -f build/*.o build/*.bin build/*.img build/*.elf

run: build/os.img
	qemu-system-i386 -drive format=raw,file=$<
