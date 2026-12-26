#pragma once

#include <stdint.h>

#define TTY_BUFFER_SIZE 1024

typedef struct {
    char buffer[TTY_BUFFER_SIZE];
    int head, tail;
} buf_queue;

typedef struct tty {
    uint16_t x, y;                  // posicao cursor
    uint16_t width, height;         // parametros tela
    uint32_t bkcolor, fgcolor;
    void (*driver_putchar)(char c, uint16_t x, uint16_t y, uint32_t bkcolor, uint32_t fgcolor);
    buf_queue buffer;
} tty_t;


void tty_putchar    (tty_t *tty, char c);
void tty_clear      (tty_t *tty);

// interface principal de escrita e leitura
int tty_write       (tty_t *tty, char *buffer, int size);
int tty_read        (tty_t *tty, char *buffer, int size);

// interface de alteração das cores
void tty_textcolor          (tty_t *tty, uint32_t color);
void tty_backgroundcolor    (tty_t *tty, uint32_t color);

void tty_push_char  (tty_t *tty, char c);
