global inb

section .text

;
; função de chamada de dispositivo
;
; expõe uma chamada para instrução in
; para alto nivel
;
inb:
    push ebp 
    mov ebp, esp 

    ; salva registradores
    push dx 

    ; pilha atual
    ; | dx ant   | <- esp
    ; | ax ant.  |
    ; | ebp ant. | <- ebp
    ; | ret eip  | [ebp + 4]
    ; | porta    | [ebp + 8]
    ; ------------

    ; recuperar parametros 
    mov dx, [ebp + 8]   ; porta

    xor eax, eax
    in al, dx   

    ; recupera registradores 
    ; dx recebe o retorno do in - não
    ; deve ser recuperado aqui
    pop dx
    pop ebp 

    ret