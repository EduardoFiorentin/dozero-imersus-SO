
ORG 0x7c00      
BITS 16

start:
        ; zerando regs de segmento
        xor ax, ax      ; xor de dois iguais -> zero
        mov ds, ax
        mov es, ax
        mov ss, ax

        ; modo de video
        mov ah, 0
        mov al, 0x13
        int 0x10


        ; ; exemplo de desenho de pixel
        ; push 2          ; cor
        ; push 100        ; linha
        ; push 100        ; coluna
        ; call putpixel
        ; add sp, 6       ; limpa parametros da pilha
        
        ; ; exemplo chamada funcao rect
        ; push 1          ; cor
        ; push 150        ; yf
        ; push 150        ; xf
        ; push 100        ; y
        ; push 100        ; x
        ; call rect
        ; add sp, 10       ; limpa parametros da pilha


        ; ; exemplo chamada funcao rect
        ; push 2          ; cor
        ; push 180        ; yf
        ; push 300        ; xf
        ; push 80        ; y
        ; push 200        ; x
        ; call rect
        ; add sp, 10       ; limpa parametros da pilha

        mov cx, 0
anima:
        ; chamando desenharetangulos
        push cx          ; cor inicial retangulos
        call desenharetangulos
        add sp, 2       ; limpa parametro da pilha

        mov ah, 0       ; rotina de esperar uma tecla
        int 0x16        ; interrupcao de teclado

        inc cx
        jmp anima

        ; finaliza programa
        jmp end
;
; Funcao putpixel - desenha pixel na tela
;
; Parametros
; coluna - coluna onde o pixel vai ser desenhado
; linha - linha onde o pixel vai ser desenhado
; cor - cor do pixel (0 a 255) 
; 
putpixel:
        ; guardando valores na pilha
        push bp
        mov bp, sp

        push ax
        push bx
        push dx         ; usado na instrucao mul internamente 
        push si
        push es

        ; atribuicao do endereco inicial da vram no segmento
        mov bx, [vram]
        mov es, bx


        ; pilha neste ponto: 
        ; | valor ant. es       | [bp - 8]  <- sp
        ; | valor ant. si       | [bp - 6]
        ; | valor ant. bx       | [bp - 4]
        ; | valor ant. ax       | [bp - 2]
        ; | valor antigo bp     | [bp + 0]  <- bp
        ; | addrs retorno (ip)  | [bp + 2]      
        ; | coluna              | [bp + 4]      
        ; | linha               | [bp + 6]      
        ; | cor                 | [bp + 8]      
        ; -----------------------                      

        ; OBS: calculo da posicao do pixel na tela
        ; A vram eh um vetor - a cada 320 pixels comeca uma linha
        ; ex:   0   a 319 - linha 1
        ;       320 a 639 - linha 2
        ; calculo: 
        ; num_linha * 320 + num_coluna
        mov ax, [bp + 6]        ; linha em ax
        mov bx, 320
        mul bx                  ; linha * 320 
                                ; resultado vai para bx|ax, mas como a multiplicacao nao ultrapassa 16 bits, sabemos que o resultado fica completo sempre em ax
        add ax, [bp + 4]        ; (linha * 320) + coluna  
        
        ; como nao podemos usar ax com enderecamento indireto, jogamos: 
        ; OBS: bl eh de 8 bits, entao nao vai trazer para ele os 16 bits de [bp + 8], mas nao tem problema, por que o que vem sao os 8 bits menos sig., e eh justamente o tamanho de cores que estamos usando
        mov si, ax              ; si <- posicao a ser desenhada 
        mov bl, [bp + 8]        ; bl <- cor a ser desenhada
        mov es:[si], bl         ; desenha pixel

        ; recupera valores anteriores dos registradores
        pop es
        pop si
        pop dx
        pop bx
        pop ax
        
        pop bp
        ret



;
; rect - desenha retangulo na tela
; 
; Parametros
; x   - coordenada x inicial 
; y   - coordenada y inicial 
; xf  - coordenada x final
; yf  - coordenada y final 
; cor - cor de preenchimento
;
rect:
        push bp
        mov bp, sp

        push bx
        push cx 
        push dx
        
        ; Pilha 
        ; | valores de regs.    | [...]      <- sp
        ; | valor antigo bp     | [bp + 0 ]  <- bp 
        ; | addrs retorno (ip)  | [bp + 2 ]      
        ; | x                   | [bp + 4 ]      
        ; | y                   | [bp + 6 ]      
        ; | xf                  | [bp + 8 ]      
        ; | yf                  | [bp + 10]      
        ; | cor                 | [bp + 12]      
        ; -----------------------     
        ; push 1          ; cor
        ; push 150        ; yf
        ; push 150        ; xf
        ; push 100        ; y
        ; push 100        ; x
        
        mov bx, [bp + 12]       ; cor
        mov dx, [bp + 6]        ; y inicial
        
linha:
        mov cx, [bp + 4]        ; valor inicial de x em cx
        cmp dx, [bp + 10]
        jae saidesenha

coluna:
        push bx                 ; cor pixel               
        push dx                 ; y pixel
        push cx                 ; x pixel        
        call putpixel           ; desenha pixel
        add sp, 6               ; limpa pilha

        inc cx                  ; incrementa contador de colunas 
        cmp cx, [bp + 8]        ; coluna atual = x final da linha - 
                                ; passa para proxima linha (inclinha)
        jz inclinha             ; pula se der igual na subtracao interna 
                                ; cx - [bp+8] == 0 -> ZF = 1 -> jz faz jump
        jmp coluna              ; ou: volta desenhando na mesma coluna - prox. pixel
inclinha:
        inc dx
        jmp linha

saidesenha:        
        pop dx
        pop cx
        pop bx
        pop bp
        ret



; 
; Funcao desenharetangulos
; 
; Desenha um conjunto de retangulos empilhados e de tamanhos diferentes,
; de fora para dentro, de forma que fiquem um dentro do outro
; 
; A cada camada, a cor eh incrementada
;
;
; Parametros:
;       corinicial - cor do primeiro retangulo - demais retangulos sao 
;               valores incrementados da inicial 
;
desenharetangulos:
        push bp
        mov bp, sp

        pusha           ; manda todos os registradores pra pilha

        ; pilha: 
        ; corinicial    addrs. ret.     bp antigo
        ; [bp + 4]      [bp + 2]        [bp + 0]
        ;                               bp/sp              

        mov ax, [bp + 4]        ; cor inicial

        ; coordenadas do primeiro retangulo (externo - maior)
        ; relativas a resolucao usada -> 320 x 200
        mov bx, 0               ; x inicial primeiro retangulo
        mov cx, 0               ; y inicial primeiro retangulo
        mov dx, 319             ; x final primeiro retangulo
        mov si, 199             ; y final primeiro retangulo

        ; di -> contador - inicia em 0
        xor di, di

        ; LOGICA DOS RETANGULOS INTERNOS
        ; Cada novo retangulo deve ser menor do que o anterior e 
        ; deve ficar no meio dele
        ; assim, eh necessario incrementar as coordenadas iniciais (xin. e yin.)
        ; e decrementar as finais (xfinal e yfinal)

looprect:
        ; desenha retangulo atual
        ; empilhar parametros para desenharect
        push ax         ; cor
        push si         ; yfinal
        push dx         ; xfinal
        push cx         ; y inicial
        push bx         ; x inicial
        call rect
        add sp, 10

        ; prepara proximo rect
        add bx, 5
        add cx, 5
        sub dx, 5
        sub si, 5
        inc di          ; incrementa contador
        inc ax          ; muda para proxima cor

        cmp di, 24
        jz fimdesenha

        jmp looprect    

fimdesenha:
        popa
        pop bp
        ret


end:    jmp end

; regiao de memoria que eh traduzida para pixels na tela
; ocorre de forma automatica - basta escrever
vram dw 0xa000

; preenchimento de zeros + assinatura ate o final dos 512B
times 510 - ($ - $$) db 0
dw 0xAA55   ; magic number de codigo bootavel 


; COMPILAR 
; nasm -f bin psyco_bootloader.asm -o boot.bin

; -f bin -> manda gerar um arquivo binario puro,
; sem cabecalhos de sistemas operacionais


; VISUALIZAR BINARIO
; objdump -D -b binary -mi386 boot.bin boot

