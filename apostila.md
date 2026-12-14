# Assembly x86 — Base teórica para desenvolvimento de um sistema operacional

Dudu, organizei este material para servir como uma apostila de acompanhamento do minicurso. A ideia é que, durante as próximas aulas, você consiga consultar tanto o significado de uma instrução quanto o motivo de ela ser utilizada no desenvolvimento do SO.

**Observação\:** tentei acessar o vídeo, mas não consegui recuperar seu conteúdo nem sua transcrição. Portanto, este material não é um resumo fiel da sequência apresentada pelo professor. Reconstruí a base teórica do assunto indicado por você, utilizando a documentação da Intel, do NASM e do OSDev como referências. Vou utilizar a sintaxe Intel/NASM e dar maior atenção ao contexto de inicialização de um sistema operacional.

# 1\. O que é Assembly?

Assembly é uma linguagem de baixo nível que representa, de maneira legível para seres humanos, as instruções de máquina de uma determinada arquitetura de processador.

Diferentemente de linguagens como C, Python e Java, o Assembly exige que o programador manipule explicitamente os recursos disponibilizados pela arquitetura do processador.

Por exemplo, considere o seguinte código em C\:

```
int a = 5;
int b = 10;
int resultado = a + b;
```



Uma representação simplificada dessa operação em Assembly x86 seria\:

```
mov ax, 5
mov bx, 10
add ax, bx
```



Nesse caso, estamos manipulando diretamente dois registradores do processador, chamados `AX` e `BX`\.

Entretanto, o processador não entende o texto `mov ax, 5`\. Ele entende instruções codificadas em binário.

Quem realiza essa tradução é um programa chamado **Assembler (montador)**, como o NASM.

O código de máquina resultante contém as instruções que a CPU pode executar.

Assembly não é uma linguagem universal. Cada arquitetura possui seu próprio conjunto de instruções, denominado **ISA — Instruction Set Architecture**\.

Assim, temos Assembly para x86, ARM, RISC-V, MIPS, entre outras arquiteturas.

# 2\. A arquitetura x86

A arquitetura x86 é uma família de arquiteturas de processadores originada com o Intel 8086, lançado em 1978.

Ao longo do tempo, ela evoluiu, aumentando a capacidade dos registradores, do endereçamento de memória e dos recursos disponibilizados ao software.

| Processador / arquitetura | Ano | Tamanho característico |
|--------|--------|--------|
| Intel 8086 | 1978 | 16 bits |
| Intel 80286 | 1982 | 16 bits |
| Intel 80386 | 1985 | 32 bits |
| x86-64 (AMD64) | 2003 | 64 bits |

Uma das características mais importantes da arquitetura x86 é sua retrocompatibilidade. Processadores x86-64 modernos ainda possuem mecanismos que permitem executar código de 16 e 32 bits.

Isso é especialmente importante durante a inicialização de um computador.

## 2.1. Modos de operação do processador

Um processador x86 moderno pode operar em diferentes modos, que determinam como ele interpreta instruções, acessa a memória e oferece mecanismos de proteção.

| Característica | Real Mode | Protected Mode | Long Mode (64 bits) |
|--------|--------|--------|--------|
| Tamanho padrão dos operandos inteiros | 16 bits | 16 ou 32 bits | 32 bits |
| Registradores de uso geral | Até 32 bits em CPUs modernas | Até 32 bits | Até 64 bits |
| Memória convencionalmente endereçável | 1 MiB | 4 GiB lineares | Espaço de endereçamento ampliado |
| Proteção de memória | Não | Sim | Sim |
| Paginação | Não | Opcional | Obrigatória |

Em um boot tradicional baseado em BIOS, o bootloader recebe o controle em Real Mode e pode preparar a transição para os modos mais avançados. [wiki.osdev.org](https://wiki.osdev.org/Real_Mode)[wiki.osdev.org](https://wiki.osdev.org/System_Initialization_%28x86%29)

No caso de um bootloader UEFI x64, o firmware já disponibiliza um ambiente de execução de 64 bits. Por isso, é importante não confundir o processo de boot BIOS com o UEFI.

# 3\. Sistemas de representação numérica

Em Assembly, é muito comum trabalhar com valores em hexadecimal, principalmente ao manipular endereços de memória, registradores e configurações de hardware.

| Decimal | Binário | Hexadecimal |
|--------|--------|--------|
| 0 | `00000000` | `0x00` |
| 1 | `00000001` | `0x01` |
| 10 | `00001010` | `0x0A` |
| 15 | `00001111` | `0x0F` |
| 16 | `00010000` | `0x10` |
| 128 | `10000000` | `0x80` |
| 255 | `11111111` | `0xFF` |
| 256 | `100000000` | `0x100` |

Cada dígito hexadecimal representa exatamente quatro bits.

No NASM, podemos representar o mesmo valor de diferentes maneiras\:

```
mov al, 65
mov al, 0x41
mov al, 01000001b
mov al, 'A'
```



Todas essas instruções armazenam o mesmo valor numérico em `AL`\.

## 3.1. Tamanho dos dados

| Nome | Tamanho | Intervalo sem sinal |
|--------|--------|--------|
| Byte | 8 bits | 0 a 255 |
| Word | 16 bits | 0 a 65.535 |
| Double Word (DWORD) | 32 bits | 0 a 4.294.967.295 |
| Quad Word (QWORD) | 64 bits | 0 a 2⁶⁴ − 1 |

É importante memorizar essas nomenclaturas, pois elas aparecem constantemente em Assembly.

## 3.2. Conversor para consulta

- Decimal
- Hexadecimal
- Binário
Seleção atual indisponível.

[Texto indicativo do campo de entrada: Digite um número sem prefixo] (Valor atual indisponível.)

# 4\. Registradores do processador

Os registradores são pequenas unidades de armazenamento localizadas internamente no processador e acessíveis diretamente pelas instruções.

Enquanto em C normalmente trabalhamos com variáveis e deixamos o compilador decidir como armazená-las, em Assembly manipulamos explicitamente os registradores.

Eles podem armazenar valores numéricos, endereços de memória, informações de controle e resultados de operações.

## 4.1. Registradores de propósito geral

| 64 bits | 32 bits | 16 bits | 8 bits | Uso tradicional |
|--------|--------|--------|--------|--------|
| RAX | EAX | AX | AH / AL | Acumulador |
| RBX | EBX | BX | BH / BL | Base |
| RCX | ECX | CX | CH / CL | Contador |
| RDX | EDX | DX | DH / DL | Dados |
| RSI | ESI | SI | SIL\* | Índice de origem |
| RDI | EDI | DI | DIL\* | Índice de destino |
| RSP | ESP | SP | SPL\* | Ponteiro da pilha |
| RBP | EBP | BP | BPL\* | Base da pilha |

*As formas SIL, DIL, SPL e BPL são acessíveis no modo de 64 bits.*

Essas são suas funções tradicionais, mas vários desses registradores podem ser utilizados livremente para armazenar outros valores. A arquitetura x86-64 também acrescenta os registradores `R8` até `R15`\. [wiki.osdev.org](https://wiki.osdev.org/CPU_Registers_x86)

## 4.2. Subdivisão dos registradores

Uma característica interessante é que `RAX`, `EAX`, `AX`, `AH` e `AL` não são cinco registradores completamente independentes.

Eles representam diferentes porções de um mesmo registrador arquitetural.

AH corresponde aos bits 8 a 15, enquanto AL corresponde aos bits 0 a 7.

Considere o seguinte código\:

```
mov ax, 0x1234
```



O resultado será\:

```
AX = 0x1234
AH = 0x12
AL = 0x34
```



Se executarmos\:

```
mov al, 0xFF
```



Teremos\:

```
AX = 0x12FF
AH = 0x12
AL = 0xFF
```



Alterar `AL` altera apenas os oito bits inferiores de `AX`\.

Uma particularidade do modo de 64 bits é que escrever em `EAX` também zera os 32 bits superiores de `RAX`, diferentemente de escritas em `AX` ou `AL`\.

## 4.3. Simulador de registradores

Experimente alterar `AH` e `AL` e observe o que acontece com `AX`\.

AX (16 bits)

# 0x

AH (8 bits)

# 0x

AL (8 bits)

# 0x

AH

> **Controle deslizante**
>
> Valor atual indisponível.
>
> **Intervalo:** 0 a 255
>
> **Incremento:** 1

AL

> **Controle deslizante**
>
> Valor atual indisponível.
>
> **Intervalo:** 0 a 255
>
> **Incremento:** 1

[Restaurar valores]

# 5\. Sintaxe básica do Assembly

Na sintaxe Intel utilizada pelo NASM, uma instrução geralmente possui a seguinte estrutura\:

```
instrucao destino, origem
```



Por exemplo\:

```
mov ax, bx
```



Essa instrução copia o conteúdo de `BX` para `AX`\.

O conteúdo de `BX` permanece inalterado.

Em uma comparação com C, seria semelhante a\:

```
ax = bx;
```



Um código Assembly também pode possuir comentários, rótulos e diretivas.

```
inicio:         ; Rótulo (label)

    mov ax, 5   ; Instrução
    mov bx, 10
    add ax, bx
```



Os comentários são iniciados por `;`\.

Os rótulos são nomes simbólicos associados a posições no código ou nos dados. Eles permitem referenciar endereços sem precisar calculá-los manualmente.

# 6\. Acessando a memória RAM

Essa é uma das partes mais importantes para compreender Assembly.

Existem diferenças fundamentais entre manipular um valor imediato, um registrador, um endereço de memória e o conteúdo armazenado naquele endereço.

```
mov ax, 0x1000
mov ax, bx
mov ax, [0x1000]
mov ax, [bx]
```



| Instrução | Significado |
|--------|--------|
| `mov ax, 0x1000` | Armazena o próprio número 0x1000 em AX |
| `mov ax, bx` | Copia o conteúdo de BX |
| `mov ax, [0x1000]` | Lê uma word da memória no offset 0x1000 |
| `mov ax, [bx]` | Lê uma word da memória no offset armazenado em BX |

**Os colchetes indicam um acesso à memória**, de maneira semelhante à desreferenciação de ponteiros em C. [nasm.us](https://nasm.us/doc/nasm03.html)

Exemplo considerando DS = 0. BX contém o endereço, enquanto AX recebe o valor armazenado na memória.

Também podemos realizar operações no sentido contrário\:

```
mov [bx], ax
```



Nesse caso, o conteúdo de `AX` é escrito na memória.

Em geral, não podemos utilizar `MOV` para copiar diretamente entre dois operandos de memória.

```
; Inválido
mov [bx], [si]

; Válido
mov ax, [si]
mov [bx], ax
```



## 6.1. Little Endian

A arquitetura x86 utiliza a organização de bytes conhecida como Little Endian.

Isso significa que, ao armazenar um valor composto por múltiplos bytes na memória, o byte menos significativo ocupa o menor endereço.

Por exemplo\:

```
mov ax, 0x1234
mov [0x1000], ax
```



Valor original

# 12

# 34

O byte 0x34 é armazenado antes do byte 0x12. Os demais bytes não são alterados.

Essa organização é especialmente importante quando trabalhamos com estruturas binárias, setores de disco, cabeçalhos de arquivos e informações do hardware.

# 7\. Segmentação de memória

No Real Mode, o processador utiliza um mecanismo de endereçamento conhecido como **Segment:Offset**\.

O endereço físico é calculado combinando o valor de um registrador de segmento com um deslocamento.

\[
Endereço = Segmento \times 16 + Offset
\]

Isso permitiu que o 8086, mesmo possuindo registradores de 16 bits, endereçasse seu espaço de memória de 20 bits, correspondente a 1 MiB.

## 7.1. Registradores de segmento

| Registrador | Nome | Função |
|--------|--------|--------|
| CS | Code Segment | Segmento do código |
| DS | Data Segment | Segmento dos dados |
| SS | Stack Segment | Segmento da pilha |
| ES | Extra Segment | Segmento adicional |
| FS | F Segment | Segmento adicional (386+) |
| GS | G Segment | Segmento adicional (386+) |

O par `CS:IP`, por exemplo, identifica a posição da próxima instrução a ser executada no Real Mode.

Considere\:

```
CS = 0x07C0
IP = 0x0000
```



O endereço calculado será\:

\[
0x07C0 \times 0x10 + 0x0000 = 0x7C00
\]

O mecanismo permite que diferentes combinações de segmento e offset representem o mesmo endereço. [wiki.osdev.org](https://wiki.osdev.org/Segmentation)

## 7.2. Calculadora Segment:Offset

Segmento (hexadecimal)

[Texto indicativo do campo de entrada: 07C0] (Valor atual indisponível.)

Offset (hexadecimal)

[Texto indicativo do campo de entrada: 0000] (Valor atual indisponível.)

[Testar 0000:7C00][Testar 07C0:0000]

No boot tradicional, a BIOS carrega o setor de inicialização no endereço físico `0x7C00`\. Por isso, esse valor aparece constantemente em minicursos de desenvolvimento de sistemas operacionais.

# 8\. Principais instruções Assembly

## 8.1. Transferência de dados

| Instrução | Função | Exemplo |
|--------|--------|--------|
| MOV | Copia um valor | `mov ax, bx` |
| XCHG | Troca dois valores | `xchg ax, bx` |
| LEA | Calcula um endereço efetivo | `lea si, [bx+4]` |
| PUSH | Coloca um valor na pilha | `push ax` |
| POP | Retira um valor da pilha | `pop ax` |

É importante distinguir `LEA` de `MOV`\.

```
mov ax, [bx+4]
lea ax, [bx+4]
```



A primeira instrução acessa o conteúdo da memória. A segunda calcula o endereço efetivo, sem ler seu conteúdo.

## 8.2. Operações aritméticas

| Instrução | Função |
|--------|--------|
| ADD | Soma |
| SUB | Subtração |
| INC | Incrementa em 1 |
| DEC | Decrementa em 1 |
| MUL | Multiplicação sem sinal |
| IMUL | Multiplicação com sinal |
| DIV | Divisão sem sinal |
| IDIV | Divisão com sinal |
| NEG | Negação aritmética |

Exemplo\:

```
mov ax, 10
add ax, 5       ; AX = 15
sub ax, 3       ; AX = 12
inc ax          ; AX = 13
dec ax          ; AX = 12
```



Instruções como `MUL` e `DIV` possuem algumas particularidades, pois utilizam determinados registradores implicitamente.

Por exemplo, em uma divisão sem sinal de 16 bits, o dividendo é armazenado no par `DX:AX`, o quociente é colocado em `AX` e o resto em `DX`\.

```
mov ax, 10
xor dx, dx
mov bx, 3
div bx

; AX = 3 (quociente)
; DX = 1 (resto)
```



## 8.3. Operações lógicas e bitwise

| Instrução | Operação |
|--------|--------|
| AND | E lógico bit a bit |
| OR | OU lógico bit a bit |
| XOR | OU exclusivo |
| NOT | Inverte todos os bits |
| SHL | Desloca os bits à esquerda |
| SHR | Desloca os bits à direita |
| SAR | Deslocamento aritmético à direita |

Essas operações são extremamente úteis no desenvolvimento de um SO, pois configurações do hardware frequentemente são representadas por bits individuais dentro de registradores.

## Simulador de operações bit a bit

Seleção atual indisponível.

Valor A

\(0x\)

> **Controle deslizante**
>
> Valor atual indisponível.
>
> **Intervalo:** 0 a 255
>
> **Incremento:** 1

Resultado

# — 0x

Uma instrução muito comum é\:

```
xor ax, ax
```



Como um valor submetido a XOR consigo mesmo resulta em zero, essa instrução é frequentemente utilizada para zerar um registrador.

# 9\. Registrador FLAGS

Além dos registradores de propósito geral, o processador possui um registrador de estado conhecido como FLAGS.

Nas diferentes versões da arquitetura, encontramos\:

- `FLAGS` — 16 bits.
- `EFLAGS` — 32 bits.
- `RFLAGS` — 64 bits.

Cada flag representa um bit que contém informações sobre o estado do processador ou sobre o resultado de determinadas operações.

| Flag | Nome | Significado |
|--------|--------|--------|
| ZF | Zero Flag | Resultado igual a zero |
| CF | Carry Flag | Transporte ou empréstimo aritmético |
| SF | Sign Flag | Bit de sinal do resultado |
| OF | Overflow Flag | Estouro aritmético com sinal |
| IF | Interrupt Flag | Controle de interrupções externas mascaráveis |
| DF | Direction Flag | Direção das operações de strings |
| PF | Parity Flag | Paridade dos oito bits inferiores do resultado |
| TF | Trap Flag | Execução passo a passo |

Por exemplo\:

```
mov ax, 5
sub ax, 5
```



Como o resultado da subtração é zero, o processador ativa `ZF`\.

Essas flags permitem que o processador tome decisões durante a execução do código.

## 9.1. Carry e Overflow

Embora parecidos, eles possuem significados diferentes.

`CF` indica um estouro ou empréstimo relevante para operações sem sinal.

`OF` indica que o resultado não pôde ser representado corretamente como um número com sinal.

Por exemplo, considerando registradores de oito bits\:

```
mov al, 255
add al, 1

; AL = 0
; CF = 1
; ZF = 1
; OF = 0
```



Já no seguinte exemplo\:

```
mov al, 127
add al, 1

; AL = 128 (ou -128 com sinal)
; CF = 0
; OF = 1
```



A CPU não precisa armazenar uma informação separada indicando se determinado número possui sinal. A interpretação depende das instruções utilizadas pelo programador.

# 10\. Comparações, saltos e controle de fluxo

Em Assembly, não existem diretamente as estruturas de alto nível `if`, `else`, `while` e `for` como em C.

Elas são construídas utilizando comparações, flags e instruções de salto.

## 10.1. Instrução CMP

```
cmp ax, bx
```



A instrução `CMP` realiza internamente uma subtração\:

```
AX - BX
```



Porém, não armazena o resultado em `AX`\. Ela apenas atualiza as flags correspondentes.

## 10.2. Instruções de salto

| Instrução | Condição |
|--------|--------|
| JMP | Salto incondicional |
| JE / JZ | Igual / Zero |
| JNE / JNZ | Diferente / Não zero |
| JC | Carry ativo |
| JNC | Carry desativado |
| JA | Maior, sem sinal |
| JB | Menor, sem sinal |
| JAE | Maior ou igual, sem sinal |
| JBE | Menor ou igual, sem sinal |
| JG | Maior, com sinal |
| JL | Menor, com sinal |
| JGE | Maior ou igual, com sinal |
| JLE | Menor ou igual, com sinal |

### Implementando um IF/ELSE

Código em C\:

```
if (a == 10) {
    b = 1;
} else {
    b = 0;
}
```



Equivalente em Assembly\:

```
    cmp ax, 10
    je igual

    mov bx, 0
    jmp fim

igual:
    mov bx, 1

fim:
```




<svg viewBox="0 0 340 262" width="100%" xmlns="http://www.w3.org/2000/svg"><rect x="106" y="4" width="128" height="37" rx="5" stroke="#888888" fill="#64748b" fill-opacity=".1" /><text x="170" y="27" text-anchor="middle" font-size="12" fill="currentColor">cmp ax, 10</text><path d="M170 41 V59" stroke="currentColor" fill="none" /><path d="M170 59 L235 100 L170 141 L105 100 Z" stroke="#d97706" fill="#d97706" fill-opacity=".1" /><text x="170" y="97" font-size="12" font-weight="bold" text-anchor="middle" fill="currentColor">ZF = 1?</text><text x="170" y="111" font-size="9" text-anchor="middle" fill="currentColor">je igual</text><path d="M105 100 H81 V162 M235 100 H259 V162" stroke="currentColor" fill="none" /><text x="56" y="94" fill="#059669" font-size="11">Sim</text><text x="274" y="94" fill="#dc2626" font-size="11">Não</text><rect x="13" y="162" width="136" height="42" rx="5" fill="#059669" fill-opacity=".09" stroke="#059669" /><text x="81" y="187" text-anchor="middle" fill="currentColor" font-size="12">mov bx, 1</text><rect x="191" y="162" width="136" height="42" rx="5" fill="#64748b" fill-opacity=".1" stroke="#888888" /><text x="259" y="187" text-anchor="middle" fill="currentColor" font-size="12">mov bx, 0</text><path d="M81 204 V220 H259 V204 M170 220 V234" stroke="currentColor" fill="none" /><rect x="126" y="234" width="88" height="24" rx="4" fill="#64748b" fill-opacity=".1" stroke="#888888" /><text x="170" y="250" text-anchor="middle" font-size="11" fill="currentColor">fim</text></svg>

### Implementando um laço de repetição

```
mov cx, 5

repetir:
    ; Instruções que serão repetidas

    dec cx
    jnz repetir
```



O registrador `CX` funciona como um contador. A cada repetição, ele é decrementado. Quando chega a zero, a flag `ZF` é ativada e o salto não ocorre.

Também existe a instrução `LOOP`, que pode realizar esse controle automaticamente usando o registrador contador apropriado ao tamanho de endereço.

# 11\. A pilha (Stack)

A pilha é uma região da memória utilizada para armazenar temporariamente valores, endereços de retorno, parâmetros e outras informações necessárias durante a execução de um programa.

Ela funciona segundo o princípio **LIFO — Last In, First Out**\.

O último elemento inserido é o primeiro a ser retirado.

Na arquitetura x86, a pilha cresce em direção aos endereços menores de memória.

Os principais registradores relacionados à pilha de 16 bits são\:

| Registrador | Função |
|--------|--------|
| SS | Segmento da pilha |
| SP | Ponteiro para o topo da pilha |
| BP | Referência para acessar dados da pilha |

## 11.1. PUSH e POP

```
mov ax, 10
mov bx, 20

push ax
push bx

pop cx
pop dx
```



O resultado será\:

```
CX = 20
DX = 10
```



Observe que a ordem foi invertida.

## 11.2. Simulador da pilha

Neste exemplo, considere `SS = 0`, `SP = 0x8000` inicialmente e operações de 16 bits, nas quais cada PUSH ocupa dois bytes.

Stack Pointer (SP)

# 0x

Ocupação

## bytes

[Texto indicativo do campo de entrada: Valor de 0 a 65535] (Valor atual indisponível.)

[PUSH] [POP]

0x8000 — posição inicial

[Reiniciar pilha]

Antes de utilizar a pilha em um bootloader, normalmente é necessário configurar corretamente `SS` e `SP`\. Caso contrário, as operações poderão sobrescrever regiões importantes da memória.

# 12\. Funções e sub-rotinas

Em Assembly, podemos utilizar rótulos em conjunto com as instruções `CALL` e `RET` para implementar funções.

```
    mov ax, 5
    call dobrar

    ; AX agora contém 10

    jmp fim

dobrar:
    add ax, ax
    ret

fim:
```



Quando o processador executa `CALL`, ele armazena na pilha o endereço de retorno e transfere a execução para a sub-rotina.

Quando executa `RET`, recupera esse endereço da pilha e retorna para a instrução seguinte à chamada.

Em um sistema operacional, esse mecanismo é fundamental para organizar o código em rotinas reutilizáveis.

Posteriormente, quando o Assembly for integrado à linguagem C, será necessário compreender também as convenções de chamada (*calling conventions*\), que determinam como argumentos são passados, resultados são retornados e registradores são preservados.

# 13\. Interrupções

Uma interrupção é um mecanismo que permite alterar temporariamente o fluxo normal de execução do processador para executar uma rotina de tratamento.

Imagine que o processador esteja executando determinado programa e o usuário pressione uma tecla.

O hardware pode sinalizar uma interrupção, permitindo que o sistema operacional execute uma rotina responsável por tratar esse evento.

Existem três categorias importantes de eventos\:

| Categoria | Origem | Exemplo |
|--------|--------|--------|
| Interrupção de hardware | Dispositivo externo | Teclado, temporizador |
| Interrupção de software | Instrução executada | `int 0x10` |
| Exceção | Condição detectada pela CPU | Divisão por zero |

<svg viewBox="0 0 340 225" width="100%" xmlns="http://www.w3.org/2000/svg"><rect x="90" y="4" width="160" height="36" rx="5" fill="#64748b" fill-opacity=".1" stroke="#888888" /><text x="170" y="26" text-anchor="middle" font-size="11" fill="currentColor">Programa em execução</text><path d="M170 40 V62 m-4 -5 l4 5 4 -5" fill="none" stroke="currentColor" /><rect x="98" y="64" width="144" height="34" rx="5" fill="#d97706" fill-opacity=".12" stroke="#d97706" /><text x="170" y="85" text-anchor="middle" font-size="12" fill="currentColor">Interrupção</text><path d="M170 98 V120 m-4 -5 l4 5 4 -5" fill="none" stroke="currentColor" /><rect x="75" y="122" width="190" height="38" rx="5" fill="#2563eb" fill-opacity=".1" stroke="#2563eb" /><text x="170" y="138" text-anchor="middle" font-size="11" fill="currentColor">Rotina de tratamento</text><text x="170" y="152" text-anchor="middle" font-size="10" fill="currentColor">Interrupt Service Routine</text><path d="M170 160 V183 m-4 -5 l4 5 4 -5" fill="none" stroke="currentColor" /><text x="183" y="175" font-size="9" fill="currentColor">IRET</text><rect x="90" y="185" width="160" height="34" rx="5" fill="#059669" fill-opacity=".1" stroke="#059669" /><text x="170" y="206" text-anchor="middle" font-size="11" fill="currentColor">Retorno ao programa</text></svg>


## 13.1. Interrupções da BIOS

Durante o boot tradicional, podemos utilizar serviços disponibilizados pela BIOS por meio de interrupções de software.

Alguns exemplos\:

| Interrupção | Serviço |
|--------|--------|
| `INT 0x10` | Serviços de vídeo |
| `INT 0x13` | Serviços de disco |
| `INT 0x16` | Serviços de teclado |
| `INT 0x15` | Serviços variados do sistema |

Cada interrupção pode oferecer diversas funções. Geralmente, um registrador, como `AH` ou `AX`, é utilizado para selecionar qual função será executada.

Por exemplo, para imprimir um caractere utilizando a BIOS\:

```
mov ah, 0x0E
mov al, 'A'
mov bh, 0
int 0x10
```



Nesse caso, `AH = 0x0E` seleciona a função de saída de caractere no modo teletipo e `AL` contém o caractere a ser impresso.

**É a BIOS que oferece esse serviço, e não a linguagem Assembly.** A instrução `INT` apenas aciona a rotina correspondente.

Essa distinção será importante quando seu sistema operacional deixar de depender dos serviços da BIOS.

# 14\. Diretivas do NASM

Nem tudo que aparece em um arquivo Assembly é uma instrução executada pelo processador.

Também existem diretivas e pseudoinstruções, que orientam o montador durante a geração do código de máquina.

| Diretiva | Função |
|--------|--------|
| BITS | Define o modo de codificação esperado |
| ORG | Define o endereço de origem assumido |
| DB | Define bytes |
| DW | Define words |
| DD | Define double words |
| DQ | Define quad words |
| EQU | Define uma constante simbólica |
| TIMES | Repete uma definição ou instrução |
| SECTION | Define uma seção |
| GLOBAL | Exporta um símbolo |
| EXTERN | Declara um símbolo externo |

Por exemplo\:

```
mensagem db "Ola, mundo!", 0
numero   dw 100
```



A pseudoinstrução `DB` coloca os bytes da mensagem no binário, incluindo um byte zero no final.

Já `DW` coloca o valor 100 utilizando dois bytes.

## 14.1. BITS e ORG

```
[bits 16]
[org 0x7C00]
```



A diretiva `BITS 16` informa ao NASM que ele deve gerar código considerando os padrões de codificação do modo de 16 bits.

A diretiva `ORG 0x7C00` informa que o código será considerado como carregado a partir daquele endereço, no contexto de um binário plano.

É importante entender que **nenhuma das duas configura fisicamente o processador ou carrega o código na memória**\. Elas apenas orientam o montador. [nasm.us](https://nasm.us/doc/nasm09.html)

# 15\. Instruções especiais para desenvolvimento de SO

Existem determinadas instruções da arquitetura x86 que você provavelmente encontrará durante o minicurso.

| Instrução | Função |
|--------|--------|
| CLI | Desabilita interrupções externas mascaráveis |
| STI | Habilita interrupções externas mascaráveis |
| HLT | Suspende a execução até um evento apropriado |
| NOP | Não realiza uma operação útil |
| IN | Lê uma porta de entrada/saída |
| OUT | Escreve em uma porta de entrada/saída |
| CLD | Limpa a Direction Flag |
| STD | Ativa a Direction Flag |
| LGDT | Carrega o registrador da GDT |
| LIDT | Carrega o registrador da IDT |
| IRET | Retorna de uma interrupção |
| CPUID | Consulta características do processador |

Algumas dessas instruções exigem privilégios específicos para serem executadas.

Também existem registradores de controle, como `CR0`, `CR2`, `CR3` e `CR4`, que serão importantes quando você estudar gerenciamento de memória, paginação e transições entre modos de operação.

Não é necessário decorar tudo agora. O importante é compreender que Assembly oferece acesso a mecanismos da arquitetura que normalmente ficam sob responsabilidade do sistema operacional.

# 16\. Aplicação prática: um primeiro bootloader

Agora podemos reunir boa parte dos conceitos apresentados em um exemplo de setor de boot tradicional para BIOS.

```
[bits 16]
[org 0x7C00]

inicio:
    cli

    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    sti
    cld

    mov si, mensagem

imprimir:
    lodsb
    cmp al, 0
    je fim

    mov ah, 0x0E
    mov bh, 0
    int 0x10

    jmp imprimir

fim:
    cli
    hlt
    jmp fim

mensagem db "Meu primeiro SO!", 0

times 510 - ($ - $$) db 0
dw 0xAA55
```



Esse exemplo didático não constitui um sistema operacional completo, mas já é um programa capaz de executar sem depender de outro sistema operacional.

Vamos compreender suas partes.

**Inicialização dos registradores\:**

```
cli
xor ax, ax
mov ds, ax
mov es, ax
mov ss, ax
mov sp, 0x7C00
sti
cld
```



Configuramos os segmentos de dados e da pilha, estabelecemos um ponteiro inicial para a pilha e garantimos que as operações de strings avancem na memória.

**Acesso à mensagem\:**

```
mov si, mensagem
```



Colocamos o offset da mensagem em `SI`\.

```
lodsb
```



A instrução `LODSB` carrega em `AL` um byte localizado em `DS:SI`\. Como utilizamos `CLD`, o registrador `SI` é incrementado automaticamente.

**Verificação do final da mensagem\:**

```
cmp al, 0
je fim
```



Caso o caractere seja zero, chegamos ao final da string.

**Impressão do caractere\:**

```
mov ah, 0x0E
mov bh, 0
int 0x10
```



Utilizamos o serviço de vídeo da BIOS.

**Preenchimento e assinatura do setor\:**

```
times 510 - ($ - $$) db 0
dw 0xAA55
```



O setor de boot tradicional possui 512 bytes. Essas linhas completam o espaço restante com zeros e inserem a assinatura de boot nos últimos dois bytes.

#### Estrutura do setor de boot

<svg viewBox="0 0 340 115" width="100%" xmlns="http://www.w3.org/2000/svg"><rect x="10" y="30" width="140" height="40" fill="#2563eb" fill-opacity=".18" stroke="#2563eb" /><rect x="150" y="30" width="126" height="40" fill="#64748b" fill-opacity=".13" stroke="#888888" /><rect x="276" y="30" width="27" height="40" fill="#059669" fill-opacity=".18" stroke="#059669" /><rect x="303" y="30" width="27" height="40" fill="#059669" fill-opacity=".18" stroke="#059669" /><text x="80" y="46" text-anchor="middle" fill="currentColor" font-size="11" font-weight="bold">Código e dados</text><text x="80" y="60" text-anchor="middle" fill="currentColor" font-size="9">Bootloader</text><text x="213" y="46" text-anchor="middle" fill="currentColor" font-size="11">Preenchimento</text><text x="213" y="60" text-anchor="middle" fill="currentColor" font-size="10">Zeros</text><text x="289.5" y="54" text-anchor="middle" fill="currentColor" font-size="11">55</text><text x="316.5" y="54" text-anchor="middle" fill="currentColor" font-size="11">AA</text><text x="10" y="21" font-size="9" fill="currentColor">Byte 0</text><text x="275" y="21" font-size="9" fill="currentColor">510</text><text x="306" y="21" font-size="9" fill="currentColor">511</text><path d="M10 78 V85 H330 V78" fill="none" stroke="currentColor" /><text x="170" y="101" font-size="12" font-weight="bold" text-anchor="middle" fill="currentColor">512 bytes</text></svg>

Representação fora de escala. A assinatura 0xAA55 aparece na memória como 55 AA devido ao Little Endian.

Para montar e testar esse código em um emulador, utilizando NASM e QEMU\:

```
nasm -f bin boot.asm -o boot.bin
qemu-system-i386 -drive format=raw,file=boot.bin
```



O exemplo foi apresentado para fins didáticos, sem execução ou teste do binário nesta conversa.

---

# 17\. Tabela de consulta rápida para a próxima aula

| Código | Interpretação |
|--------|--------|
| `mov ax, 10` | AX recebe 10 |
| `mov ax, bx` | AX recebe o conteúdo de BX |
| `mov ax, [bx]` | AX recebe o conteúdo da memória |
| `mov [bx], ax` | Escreve AX na memória |
| `mov si, mensagem` | SI recebe o offset da mensagem |
| `xor ax, ax` | Zera AX |
| `add ax, bx` | AX = AX + BX |
| `sub ax, bx` | AX = AX − BX |
| `inc ax` | AX = AX + 1 |
| `dec ax` | AX = AX − 1 |
| `cmp ax, bx` | Compara AX e BX |
| `test ax, ax` | Atualiza flags, útil para verificar se AX é zero |
| `jmp inicio` | Salta para o rótulo inicio |
| `je inicio` | Salta se ZF = 1 |
| `jne inicio` | Salta se ZF = 0 |
| `push ax` | Coloca AX na pilha |
| `pop ax` | Retira um valor da pilha |
| `call funcao` | Chama uma sub-rotina |
| `ret` | Retorna da sub-rotina |
| `int 0x10` | Aciona a interrupção 0x10 |
| `cli` | Desabilita interrupções mascaráveis |
| `sti` | Habilita interrupções mascaráveis |
| `hlt` | Suspende a execução |
| `db` | Define bytes |
| `dw` | Define words |
| `org` | Define a origem assumida |
| `bits 16` | Configura a codificação padrão de 16 bits |

# 18\. Checklist de conhecimentos

## Acompanhamento dos estudos

### /

% dos conceitos revisados

[Reiniciar checklist]

# 19\. Documentações para manter como referência

| Material | Finalidade |
|--------|--------|
| [Intel Software Developer's Manual](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html) | Documentação oficial da arquitetura x86 |
| [NASM Documentation](https://www.nasm.us/doc/) | Sintaxe, diretivas e funcionamento do montador |
| [OSDev Wiki — CPU Registers](https://wiki.osdev.org/CPU_Registers_x86) | Registradores do processador |
| [OSDev Wiki — Real Mode](https://wiki.osdev.org/Real_Mode) | Funcionamento do modo real |
| [OSDev Wiki — Segmentation](https://wiki.osdev.org/Segmentation) | Segmentação de memória |
| [OSDev Wiki — System Initialization](https://wiki.osdev.org/System_Initialization_%28x86%29) | Inicialização de computadores x86 |
| [Felix Cloutier — x86 Instruction Reference](https://www.felixcloutier.com/x86/) | Consulta rápida das instruções |

A documentação da Intel é dividida em volumes. O volume 1 apresenta a arquitetura básica, o volume 2 descreve as instruções e o volume 3 trata dos mecanismos diretamente relacionados ao desenvolvimento de sistemas operacionais. [intel.com](https://www.intel.com/content/www/us/en/content-details/858440/intel-64-and-ia-32-architectures-software-developer-s-manual-combined-volumes-1-2a-2b-2c-2d-3a-3b-3c-3d-and-4.html)

---

**O principal entendimento que você deve levar para as próximas aulas\:** programar em Assembly não é simplesmente escrever código utilizando instruções mais curtas ou primitivas. É programar utilizando explicitamente o modelo de funcionamento que a arquitetura do processador disponibiliza.

Quando você compreender como os registradores, a memória, as flags, a pilha e as interrupções interagem, o código de um bootloader começará a fazer sentido. E, principalmente, você deixará de apenas reproduzir as instruções do professor para entender por que cada uma delas precisa estar ali.