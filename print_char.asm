BITS 32

section .text
GLOBAL print_char
GLOBAL cursor_pos

; Função que imprime um caractere na tela
;
; Parâmetro:
;   caractere - caracter a ser impresso
;
print_char:
    push ebp
    mov ebp, esp

    ; pilha atual
    ; | bp ant.  | <- sp / bp
    ; | ret ip   | [bp + 4]
    ; | arg char | [bp + 8]
    ; ------------

    ; ah e al formam o ax, que representa os 16 bits 
    ; do caractere a ser desenhado
    mov ah, 0x7             ; letra cinza e fundo preto
    mov al, [ebp + 8]       ; caractere a ser impresso

    ; local de base da memoria onde é escrito para 
    ; caracteres em tela
    mov esi, 0xb8000

    mov ebx, [cursor_pos]
    mov [esi + ebx], ax

    ; passa o cursor para o proximo caractere
    add word [cursor_pos], 2

    pop ebp
    ret

cursor_pos:
    ; posição do cursor global - 16 bits
    ; relativa ao inicio da regiao de memoria correspondente
    dw 1600 - 160