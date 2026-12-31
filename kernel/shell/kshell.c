#include <stdint.h>
#include "../tty/tty.h"
#include "../lib/include/kstdio.h"
#include "../global/global.h"
#include "../drivers/keyboard.h"
#include "command.h"

extern tty_t tty_default;

#define HEADER_BG_COLOR     0
#define HEADER_TEXT_COLOR   3

void header() {
    tty_textcolor(&tty_default, HEADER_TEXT_COLOR);
    tty_backgroundcolor(&tty_default, HEADER_BG_COLOR);
    
    kprintf("+------------------------------------------------------------------------------+\n");
    kprintf("|                                                                              |\n");
    kprintf("|        ___  _   _ ___  _   _ _  _ _____ _   _     ___  ___                   |\n");
    kprintf("|       |   \\| | | |   \\| | | | \\| |_   _| | | |   / _ \\/ __|                  |\n");
    kprintf("|       | |) | |_| | |) | |_| | .` | | | | |_| |  | (_) \\__ \\                  |\n");
    kprintf("|       |___/ \\___/|___/ \\___/|_|\\_| |_|  \\___/    \\___/|___/                  |\n");
    kprintf("| Kernel version: %s | SO Version: %s | Kshell version: %s                  |\n", KERNEL_VERSION, SO_VERSION, KSHELL_VERSION);
    kprintf("|                                                                              |\n");
    kprintf("+------------------------------------------------------------------------------+\n");

    kprintf("                                                                                \n");
    tty_textcolor(&tty_default, 7);
    tty_backgroundcolor(&tty_default, 0);
}

void prompt() {
    // uint32_t fgcolor = tty_default.fgcolor;
    // tty_textcolor(&tty_default, 2);
    // kprintf("root@eduardo");
    // tty_textcolor(&tty_default, 7);
    // kprintf(":");
    // tty_textcolor(&tty_default, 3);
    // kprintf("~/ ");
    // tty_textcolor(&tty_default, 7);
    // kprintf("$ ");
    // tty_textcolor(&tty_default, fgcolor);
    
    kprintf(" > ");
}


void kshell() {
    header();
    prompt();
    
    // TODO Remover pooling quando tiver 
    // interrupções
    
    char *cmd;    
    while(1) {
        cmd = kgets();
        kprintf("\n");
        run(cmd);
        prompt();
    }
}