#include "command.h"
#include <stdint.h>
#include "../tty/tty.h"
#include "../lib/include/kstdio.h"
#include "../global/global.h"

extern tty_t tty_default;

void exec_clear(uint8_t argc, char *argv[MAX_ARGS]) {
    kclear();
}

void exec_version(uint8_t argc, char *argv[MAX_ARGS]) {
    kprintf("\n\
        DUDUNTU version: %s\n \
        Kernel version: %s\n \
        Kshell version: %s\n", \
        SO_VERSION, KERNEL_VERSION, KSHELL_VERSION \
    );
}

void exec_setcolor(uint8_t argc, char *argv[MAX_ARGS]) {
    const char* strfgcolor = argv[0];
    const char* strbkcolor = argv[1];

    uint32_t fgcolor = 0, bkcolor = 0;

    // conversão dos valores string em numerico
    // TODO Alterar para função global strtoint quando existir
    while (*strfgcolor) {
        fgcolor = fgcolor * 10 + (*strfgcolor - '0');
        strfgcolor++;
    }
    while (*strbkcolor) {
        bkcolor = bkcolor * 10 + (*strbkcolor - '0');
        strbkcolor++;
    }

    tty_textcolor(&tty_default, fgcolor);
    tty_backgroundcolor(&tty_default, bkcolor);
}

void exec_echo(uint8_t argc, char *argv[MAX_ARGS]) {
    kprintf("\n");
    for (int i = 0; i < argc; i++) {
        kprintf("%s ",argv[i]);
    }
    kprintf("\n");
}