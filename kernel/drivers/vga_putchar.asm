BITS 32

section .text
GLOBAL vga_putchar

; Função que implementa driver de comunicação
; com controlador de video em modo texto
; para impressao de caractere na tela
;
; Parâmetro:
;   c   - caracter a ser impresso
;   x   - posicao x do cursor do cursor
;   y   - posicao y do cursor do cursor 
;   bkc - cor de fundo 
;   fgc - cor do texto
;
vga_putchar:
    push ebp
    mov ebp, esp
    pusha

    ; pilha atual
    ; | regs     | <- esp
    ; | ebp ant. | <- ebp
    ; | ret eip  | [bp + 4]
    ; | c        | [bp + 8]
    ; | x        | [bp + 12]
    ; | y        | [bp + 16]
    ; | bkc      | [bp + 20]
    ; | fgc      | [bp + 24]
    ; ------------

    ; transformar posição do cursor x e y em posição na memoria
    ; pos = y * 80 + x
    ; como cada caractere usa 2 bytes, temos:
    ; pos = y * (80 * 2) + (x * 2)
    ; pos = y * 160 + 2x

    ; dererminacao das posições
    xor eax, eax            ; garante que nao tenha sujeira na parte 
                            ;       superior em eax
    mov cx, [ebp + 12]      ; x do cursor
    mov ax, [ebp + 16]      ; y do cursor
    
    mov bx, 160     
    mul bx          ; multiplica automaticamente por ax 
                    ; resposta vai para ax direto
    shl cx, 1       ; multiplica cx por 2 com deslocamento
    add ax, cx      ; ax = 160y + 2x

    
    ; Configuração de cores ------------------------------
    
    ; No modo texto, temos 8 bits de representação
    ; 4 para cor do texto e 4 para o fundo
    ; Nos parametros, temos 32 bits para cor do
    ; texto e 32 para o fundo (nos menos significativos)
    ; 
    ; Para configurar, pegamos os 4 bits de cor de fundo, 
    ; colocamos no registrador e deslocamos pra esquerda.
    ; Depois, nos 4 bits menos significativos, colocamos
    ; a cor do texto
    
    ; bh e bl formam o bx, que representa os 16 bits 
    ; do caractere a ser desenhado
    mov bh, [ebp + 20]      ; letra cinza e fundo preto
    shl bh, 4
    or bh, [ebp + 24]        ; coloca a cor do texto nos
                            ; bits menos significativos
    
    mov bl, [ebp + 8]       ; caractere a ser impresso


    ; local de base da memoria onde é escrito para 
    ; caracteres em tela
    mov esi, 0xb8000

    ; mov ebx, [cursor_pos]
    mov [esi + eax], bx

    ; passa o cursor para o proximo caractere
    ; add word [cursor_pos], 2

    popa
    pop ebp
    ret
