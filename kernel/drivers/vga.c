// #include "vga.h"
#include "port.h"

void vga_setcursorpos(uint16_t x, uint16_t y) {
    uint16_t pos = y * 80 + x;
    
    // endereços de envio nas instruções abaixo são
    // listados no protocolo de controle do cursor

    // prepara a controladora para receber os 
    // 8 bits menos significativos da posição linear
    outb(0x3d4, 0x0f);

    // joga esses bits para a porta 0x3d5
    // obs: 0xff - 0000000011111111 - mantém
    // apenas os 8 bits menos significativos
    outb(0x3d5, (uint8_t)(pos & 0xff));

    // prepara a controladora para receber os 
    // 8 bits mais significativos da posição linear
    outb(0x3d4, 0x0e);

    // pegar os bits mais significativos e mandar 
    // para a porta 0x3d5 ->
    // (pos >> 8) - desloca os 8 mais sig. para a
    // posição dos 8 menos sig. 
    // & 0xff - zera o local dos mais significativos
    outb(0x3d5, (uint8_t)(pos >> 8) & 0xff);
}