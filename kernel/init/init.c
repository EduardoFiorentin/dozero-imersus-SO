#include <stdint.h>
#include "../proc/proc.h"
#include "../tty/tty.h"
#include "../drivers/vga.h"
#include "../include/stddef.h"
#include "../include/unistd.h"
#include "../drivers/keyboard.h"

extern process_t    current_process;
extern tty_t        tty_default;        // terminal padrão

void kernel_init() {
    static process_t kernel_process;
    static tty_t tty = {
        .driver_putchar =       (void (*)(char, uint16_t, uint16_t, uint32_t, uint32_t)) vga_putchar,
        .driver_setcursorpos = (void (*)(char, uint16_t, uint16_t, uint32_t, uint32_t)) vga_setcursorpos,
        .width = 80,                    // largura padrão
        .height = 25,                   // altura padrão
        .bkcolor = 0,                   // cor padrao do fundo
        .fgcolor = 7                    // cor padrao da letra
    };
    tty_default = tty;


    static file_ops_t tty_ops_out = {
        .read = NULL,

        // converte para o tipo de retorno esperado pelo write
        // só por conta do void* do write
        .write = (int(*)(void *, char *, int)) tty_write
    };

    static file_t fstdout = {
        .ctx = &tty_default,
        .ops = &tty_ops_out
    };
    
    static file_ops_t tty_ops_in = {
        .read = (int(*)(void *, char *, int)) tty_read,
        .write = NULL
    };

    static file_t fstdin = {
        .ctx = &tty_default,
        .ops = &tty_ops_in
    };

    kernel_process.fd_table[STDIN] = &fstdin;
    kernel_process.fd_table[STDOUT] = &fstdout;
    kernel_process.fd_table[STDERR] = &fstdout;

    current_process = kernel_process;

    // TODO Acoplamento para teste
    // remover futuramente
    keyboard_init(&tty_default);
}