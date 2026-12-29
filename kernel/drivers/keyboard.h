#pragma once
#include "port.h"


// implementa o protocolo ps2 
// chamamos a porta 60 
// retorna scancode relativo à tecla
// pressionada

// ler scancode e traduzir para o 
// layout do teclado sendo usado

// cada tipo de teclado deve ter 
// um desses drivers

#define KEYBOARD_DATA_PORT     0x60
#define KEYBOARD_STATUS_PORT    0x64


typedef struct {
    int scancode;   
    char key;       // tecla decodificada
    int shift;      // tecla shift pressionada
    int pressed;    // tecla está pressionada
    int released;   // tecla está liberada
} keyboard_t;

uint8_t get_scancode();
char decode_scancode(uint8_t scancode);

// TODO Implementar quando trabalhar com 
// interrupção
void keyboard_handle();

void keyboard_init(void *ctx);
void keyboard_read();