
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
        mov sp, 0x7000


        ; carregar kernel na memoria
        mov ah, 2       ; rotina de leitura de setores da bios
        mov al, 4       ; quantos setores serao lidos
        mov cl, 2       ; setor inicial de carregamento
        
        ; parametros necessarios para emulacao da leitura de discos antigos
        ; parametros ainda sao obrigatorios --------------
        mov ch, 0       ; qual cilindro ler
        mov dh, 0       ; qual a cabeca que le
        mov dl, 0x80    ; manda ler do primeiro dispositivo conectado

        ; interrupcao da bios de carga de dados para RAM
        mov bx, 0x1000
        int 0x13

        ; executar kernel
        ; definido no projeto que sera gravado a partir do endereco 0x1000
        ; segmento + desloc
        jmp 0x0000:0x1000


end: 

        ; pular para nao executar os zeros que colocamos a seguir para completar 
        ; 512 Bytes necessarios para o bootloader
        jmp end



; completar para ficar com exatamente 512 Bytes
; 510 - ($ - $$) -> 510 - (espaco que ocupa o codigo) - ()
times 510 - ($ - $$) db 0

; Os ultimos 2 Bytes corrrespondem a bytes de assinatura especificos 
dw 0xAA55   ; magic number de codigo bootavel 



; COMPILAR 
; nasm -f bin bootloader.asm -o boot.bin

; -f bin -> manda gerar um arquivo binario puro,
; sem cabecalhos de sistemas operacionais - binario flat,
; com endereços ja resolvidos


; VISUALIZAR BINARIO
; objdump -D -b binary -mi386 boot.bin boot

