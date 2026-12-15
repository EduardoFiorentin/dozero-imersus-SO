# dozero-imersus-SO
Sistema operacional simples, desenvolvido do zero, acompanhando a playlist do youtube do canal dozero

# COMPILAÇÃO E EXECUÇÃO
```sh
nasm -f bin bootloader.asm -o boot.bin
nasm -f elf32 kernel_entry.asm -o kernel_entry.o

```