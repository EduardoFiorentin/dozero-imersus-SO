
; diretivas de compilacao

; trecho de documentacao - https://wiki.osdev.org/System_Initialization_(x86): 
; "The BIOS transfers 512 bytes of data from each device that exists, into physical memory starting at address 0x7c00. If the last two bytes transferred are 0x55, and then 0xAA, then the BIOS considers this to be a valid bootsector, and starts running the code that now begins at 0x7c00. "

; avisa o montador que o codigo eh planejado para comecar neste endereco
; permite calculo correto de posicoes, como as dos rotulos
ORG 0x7c00      
BITS 16         ; dita que o sistema eh em 16bits

start:

        ; inicializar registradores de segmento em zero
        ; assim, os enderecos usados sao apontados pelos proprios enderecos das instrucoes
        xor ax, ax      ; xor de dois iguais -> zero
        mov ds, ax
        mov es, ax
        mov ss, ax


        ; carregar kernel na memoria
        ; [...]


        ; Imprimir na tela
        mov ah, 0x0e        ; Rotina de impressao na tela - posicao atual do cursor
        mov si, mens
print:    
        ; imprimir mensagem
        mov al, [si]
        cmp al, 0
        jz modografico
        int 0x10
        inc si
        jmp print


modografico: 
        ; rotina para esperar uma tecla
        mov ah, 0
        int 0x16
        
        
        ; configuracao do modo de video
        ; 
        mov ah, 0       ; rotina de bios que seta para o modo de video
        mov al, 0x13    ; 320 x 200 x 8 bits (256 cores)
        int 0x10

        ; desenhos
        ; a regiao de memoria que eh usada para o modo grafico comeca em 0xa000 (x16 para o endereco real) e e segue com os bytes da sequencia
        
        ; como eh uma regiao fora do seguimento que usamos inicialmente, temos que usar outro (es)
        mov ax, 0xa000
        mov es, ax
        mov di, 0
        mov cl, 0

drawloop: 


        ; byte ptr - define o tamanho a ser gravado -> 1 byte
        ; OBS: usa cx (16 bits) para conseguir contar todo o 
        ; enderecamento de memoria correspondente a tela, mas
        ; usa so a parte baixa para as cores (ainda fica 8 bits),
        ; que eh o modo configurado
        mov byte es:[di], ch

        inc di
        inc cx
        cmp cx, 64000
        je end
        jmp drawloop 
        jmp end

end: 
        jmp end

mens    db "Iniciando sistema operacional Imersus!", 13, 10, "Pessione uma tecla para ir para o modo grafico...", 13, 10, 0
    

        ; pular para nao executar os zeros que colocamos a seguir para completar 
        ; 512 Bytes necessarios para o bootloader


; completar para ficar com exatamente 512 Bytes
; 510 - ($ - $$) -> 510 - (espaco que ocupa o codigo) - ()
times 510 - ($ - $$) db 0

; Os ultimos 2 Bytes corrrespondem a bytes de assinatura especificos 
dw 0xAA55   ; magic number de codigo bootavel 



; COMPILAR 
; nasm -f bin bootloader.asm -o boot.bin

; -f bin -> manda gerar um arquivo binario puro,
; sem cabecalhos de sistemas operacionais


; VISUALIZAR BINARIO
; objdump -D -b binary -mi386 boot.bin boot

