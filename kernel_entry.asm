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
    jz gotokernel
    inc si
    int 0x10
    jmp nextchar

gotokernel:
    call kmain
    jmp $       ; loop infinito


section .data
    
    msg db "Carregando kernel... v1.0.0", 10, 13, 0


; compilar arquivo
; nasm -f elf32 kernel_entry.asm -o kernel_entry.o