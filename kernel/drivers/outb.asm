global outb

section .text

;
; função de chamada de dispositivo
;
; expõe uma chamada para instrução out
; para alto nivel
;
outb:
    push ebp 
    mov ebp, esp 

    ; salva registradores
    push ax
    push dx 

    ; pilha atual
    ; | dx ant   | <- esp
    ; | ax ant.  |
    ; | ebp ant. | <- ebp
    ; | ret eip  | [bp + 4]
    ; | porta    | [bp + 8]
    ; | valor    | [bp + 12]
    ; ------------

    ; recuperar parametros 
    mov dx, [ebp + 8]   ; porta
    mov al, [ebp + 12]  ; valor

    out dx, al

    ; recupera registradores 
    pop dx
    pop ax
    pop ebp 

    ret