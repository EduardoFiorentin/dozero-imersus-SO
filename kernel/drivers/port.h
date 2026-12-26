/**
 * Declara as funções de envio de dados
 * para portas de dispositivos, implementadas
 * em inb.asm e outb.asm
 */

#pragma once
#include <stdint.h>

void    outb (uint16_t, uint8_t);
uint8_t inb  (uint16_t);