BITS 16

; sections servem para declarar o que cada parte do codigo faz
; usada pelo linker para organizar o codigo, juntando partes 
; que fazem a mesma coisa
;
; Tambem eh usado por um componente loader para proteger
; diferentes trechos de operacoes invalidas (executar em
; area de dados, escrever em area de instrucoes, etc)
section .text   ; area de instrucoes

GLOBAL _start   ; torna a inicializacao do SO visivel globalmente
EXTERN kmain    ; importa um kmain definido em outro ponto

_start:
    
    ; mostrar mensagem de entrada
    mov ah, 0x0e
    mov si, msg

nextchar:
    mov al, [si]
    cmp al, 0
    jz loadgdt
    inc si
    int 0x10
    jmp nextchar

loadgdt:

    ; Carregar GDT - tabela global de descritores
    ; durante o carregamento não pode haver interrupção
    ; de hardware - devemos desativar
    cli 
    lgdt [gdt_descriptor]

    ; mais a frente, interrupções devem ser reativadas

    ; configurar registrador CR0
    ; informa arq. para mudar para modo protegido
    ; não pode ser escrito com valor imediato
    mov eax, cr0    ; altera apenas o bit menos significativo
    or eax, 0x1     ;   para 1, e mantém o resto
    mov cr0, eax

    ; Para iniciar o modo protegido, precisamos saltar para
    ; a região que executará neste modo
    ; o saldo configura automaticamente o reg de codigo (cs)
    ; para apontar para o segmento correto (0x8)
    jmp 0x8:gotokernel     ; segmento_de_codigo:deslocamento



; A partir daqui, já passa a ser 32 bits
BITS 32
gotokernel:
    ; configura todos os registradores de dados
    ; para apontar para o segmento de dados
    mov ax, 0x10
    mov ds, ax
    mov es, ax      
    mov gs, ax
    mov fs, ax
    mov ss, ax

    ; definir area da pilha (esp - deslocamento da pilha)
    mov esp, 0x90000    ; endereço sugerido - região longe e inutilizada

    call kmain
    jmp $       ; loop infinito


section .data
; Em modo protegido, os registradores de segmento devem apontar 
; para os descritores respectivos:
; cs - 0x8  - segundo segmento  - codigo do kernel
; ds - 0x10 - terceiro segmento - dados do kernel
gdt_start:                      ; inicio da tabela de descritores
    dq 0x0000000000000000       ; descritor nulo        - seg no deslocamento 0
    dq 0x00CF9A000000FFFF       ; descritor de codigo   - seg no deslocamento 8
    dq 0x00CF92000000FFFF       ; descritor de dados    - seg no deslocamento 16
gdt_end:

; região que descreve as caracteristicas da tabela de descritores
; tamanho - primeira palavra - arquitetura suporta até 16 bits
;       de endereçamento para a gdt
; onde começa a tabela na memoria
gdt_descriptor:
    dw gdt_end - gdt_start - 1  ; calcula o tamanho que a tabela tem
    dd gdt_start                ; onde a tabela começa



msg db "Carregando kernel... v1.0.0", 10, 13, 0


; compilar arquivo
; nasm -f elf32 kernel_entry.asm -o kernel_entry.o