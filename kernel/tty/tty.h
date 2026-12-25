#pragma once

typedef struct tty {
    int x, y;               // posicao cursor
    int width, height;      // parametros tela
    void (*driver_putchar)(char c, int x, int y);    // assinatura funcao
} tty_t;


void tty_putchar    (tty_t *tty, char c);
void tty_clear      (tty_t *tty);

int tty_write       (tty_t *tty, char *buffer, int size);
int tty_read        ();