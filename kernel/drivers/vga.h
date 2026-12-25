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