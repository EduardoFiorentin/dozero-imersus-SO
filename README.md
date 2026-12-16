# dozero-imersus-SO
Sistema operacional simples, desenvolvido do zero, acompanhando a playlist do youtube do canal dozero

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


# Conserto 

Estas são as correções pontuais, **sem aplicá-las**:

1. **Destino da leitura ausente — [bootloader.asm:24](/home/eduardo/projetos/dozero-imersus-SO/bootloader.asm:24)**  
   A BIOS carrega os setores no endereço `ES:BX`. Você zerou `ES`, mas não definiu `BX`. Antes de `int 0x13`, precisa:
   ```asm
   mov bx, 0x1000
   ```
   Isso faz o destino coincidir com o endereço do `jmp` e do linker.

2. **Imagem menor que a leitura solicitada — [temp.sh:16](/home/eduardo/projetos/dozero-imersus-SO/temp.sh:16)**  
   `mov al, 4` pede quatro setores **após** o bootloader. São necessários 2.560 bytes no total, mas a imagem tem 956. Mantendo os quatro setores da aula, depois de `cat`:
   ```sh
   truncate -s 2560 os.img
   ```

3. **Retorno incompatível com a chamada do C — [print_char.asm:35](/home/eduardo/projetos/dozero-imersus-SO/print_char.asm:35)**  
   O GCC com `-m16` gera chamadas que empilham um endereço de retorno de quatro bytes. Seu `ret` retira apenas dois. A alteração mínima é:
   ```asm
   o32 ret
   ```
   **O seu `[bp + 6]` está correto enquanto você mantiver `push bp`**: dois bytes do BP salvo mais quatro do retorno. Não precisa reescrever a função.

4. **Entrada no C — [kernel_entry.asm:30](/home/eduardo/projetos/dozero-imersus-SO/kernel_entry.asm:30)**  
   Para seguir a mesma convenção:
   ```asm
   call dword kmain
   ```
   E, em [bootloader.asm:20](/home/eduardo/projetos/dozero-imersus-SO/bootloader.asm:20), use `mov esp, 0x7000`: o GCC utiliza `ESP` inteiro. Esses ajustes evitam depender de uma pilha incompatível ou parcialmente inicializada.

5. **Comando incorreto no Markdown — [README.md:10](/home/eduardo/projetos/dozero-imersus-SO/README.md:10)**  
   Onde está `gcc -m16 -ffreestanding -c kernel`, deveria estar:
   ```sh
   gcc -m16 -ffreestanding -c kernel.c -o kernel.o
   ```
   O `temp.sh` já estava correto nesse ponto. O `&&` depois do último comando do README também deve sair.

Outro detalhe da impressão: `int 0x10` usa `BH` para escolher a página de vídeo. Inicializar `BH=0` antes de imprimir evita depender do valor anterior desse registrador.

Os dois primeiros problemas já explicam por que a execução pode nem chegar à primeira mensagem. Nenhum deles exige acrescentar tratamento de erros ou funcionalidades ao kernel.