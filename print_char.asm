; chamada de sistema (BIOS) para printar um
; char na tela

BITS 16


section .text
GLOBAL print_char


; Função que imprime um caractere na posição corrente
; do cursor
;
; Parâmetro:
;   caractere - caracter a ser impresso
print_char:
    ; função que será chamada em alto nível
    ; segue convenção cdecl

    push bp
    mov bp, sp

    ; pilha atual
    ; | bp ant.  | <- sp / bp
    ; | ret ip   | [bp + 2]
    ; | arg char | [bp + 4]
    ; |          | [bp + 6]
    ; ------------

    mov ah, 0x0e        ; rotina implessao
    mov al, [bp + 6]
    int 0x10            ; interrupção para impressao

    pop bp
    ret