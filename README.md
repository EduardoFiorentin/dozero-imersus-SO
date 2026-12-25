# dozero-imersus-SO
Sistema operacional simples, desenvolvido do zero, acompanhando a playlist do youtube do canal dozero

O projeto é um simples sistema de estudo 

# COMPILAÇÃO E EXECUÇÃO
```sh
# Compilações
nasm -f bin bootloader.asm -o boot.bin &&
nasm -f elf32 kernel_entry.asm -o kernel_entry.o &&
nasm -f elf32 print_char.asm -o print_char.o &&
gcc -m16 -ffreestanding -c kernel &&

# linking
ld -m elf_i386 -T linker.ld kernel_entry.o kernel.o print_char.o -o kernel.elf &&

# Transformar elf linkado em binario flat sem anotações, cabeçalhos e etc
objcopy -O binary kernel.elf kernel.bin &&

# Concatenar com bootloader
cat boot.bin kernel.bin > os.img &&

# Simular
qemu-system-i386 -drive format=raw,file=os.img &&
```