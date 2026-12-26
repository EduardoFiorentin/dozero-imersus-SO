#pragma once

#include <stdint.h>

/**
 * vga_putchar
 * 
 * Parametros:
 *  caractere
 *  posicao x
 *  posicao y
 */
void vga_putchar(char, uint16_t, uint16_t);

/**
 * Setter da posição do cursor do modo vga
 * em modo texto
 */
void vga_setcursorpos(uint16_t x, uint16_t y);