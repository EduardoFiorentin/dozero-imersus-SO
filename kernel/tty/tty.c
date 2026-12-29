#include "tty.h"
#include "../drivers/keyboard.h"

tty_t tty_default;

// funções de escrita e leitura de dados
// ---------------------------------------------------------

/**
 * Implementa o push de caracteres vindos de escrita 
 * externa para o buffer interno do tty
 */
void tty_push_char(tty_t *tty, char c) {
    int next = (tty->buffer.head + 1) % TTY_BUFFER_SIZE;
    if (next != tty->buffer.tail) {
        tty->buffer.buffer[tty->buffer.head] = c;
        tty->buffer.head = next;
    }
}

/**
 * Leitura do buffer de entrada de caracteres
 * 
 * Implementação bloqueante - fica esperando 
 * um caractere entrar para prosseguir o
 * processamento
 */
int tty_read(tty_t *tty, char *buf, int size) {
    
    int i = 0;
    while (i < size) {

        // TODO remover pooling quando tiver interrupção
        // while(tty->buffer.head == tty->buffer.tail);
        
        // TODO Remover acoplamento quando refatorar chamada do keyboard
        keyboard_read();
        if (tty->buffer.head == tty->buffer.tail) return 0;
        
        buf[i++] = tty->buffer.buffer[tty->buffer.tail];
        tty->buffer.tail = (tty->buffer.tail + 1) % TTY_BUFFER_SIZE;
        
        if (buf[i - 1] == '\n') {
            break;
        }
    }
    return i;
}

/**
 * 
 */
int tty_write(tty_t *tty, char *buffer, int size) {
    for (int i = 0; i < size; i++) {
        tty_putchar(tty, buffer[i]);
    }
}


// controle de cores
// ---------------------------------------------------------

void tty_textcolor(tty_t *tty, uint32_t color) {
    tty->fgcolor = color;
}

void tty_backgroundcolor(tty_t *tty, uint32_t color) {
    tty->bkcolor = color;
}

// controle de cursor
void tty_setcursorpos(tty_t *tty, uint16_t x, uint16_t y) {
    tty->driver_setcursorpos(x, y);
    tty->x = x;
    tty->y = y;
}


// Funções de base
// ---------------------------------------------------------

/**
 * Implementa o comportamento da impressão 
 * de caracteres
 */
void tty_putchar(tty_t *tty, char c) {
    if (c == '\n' || tty->x >= tty->width) {
        tty->y++;
        tty->x = 0;
    }
    if (c == '\b') {
        tty->x--;
    }
    if (c != '\n') {
        // se for backspace, imprime espaço vazio para
        //  apagar o caractere daquela posição
        // senão imprime o caractere normalmente
        tty->driver_putchar(c != '\b' ? c : ' ', tty->x, tty->y, tty->bkcolor, tty->fgcolor);
        if (c != '\b') tty->x++;
    }

    tty_setcursorpos(tty, tty->x, tty->y);
}

/**
 * Limpeza total da tela
 */
void tty_clear(tty_t *tty) {
    int x, y;
    tty_setcursorpos(tty, 0, 0);
    for (y = 0; y < tty->height; y++) {
        for (x = 0; x < tty->width; x++) {
            tty_putchar(tty, ' ');
        }
    }
    tty_setcursorpos(tty, 0, 0);
}

