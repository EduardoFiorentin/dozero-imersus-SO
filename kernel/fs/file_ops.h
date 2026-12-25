#pragma once

// cada dispositivo que este sistema for comunicar deve ter
// uma implementação de write e uma de read compatível com
// a interface abaixo

/**
 * estrutura que armazena as implementações específicas de
 * read e write de dispositivos - equivalente à estrutura de 
 * tabela de descritores (?)
 * 
 * ctx - implementação das funções de comunicação compativeis
 * com o dispositivo a ser usado (ex: terminal - passar tty
 * como ctx)
 * 
 */
typedef struct {
    int (*read)(void *, char *, int);
    int (*write)(void *, char *, int);
} file_ops_t;

