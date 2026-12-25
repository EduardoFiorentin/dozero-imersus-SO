#include "../proc/proc.h"
#include "../tty/tty.h"
// #include "../fs/file.h"
// #include "../fs/file_ops.h"
#include "../drivers/vga.h"
#include "../include/stddef.h"
#include "../include/unistd.h"

extern process_t    current_process;
extern tty_t        tty_default;        // terminal padrão

void kernel_init() {
    static process_t kernel_process;
    static tty_t tty = {
        .driver_putchar = vga_putchar,
        .width = 80,                    // largura padrão
        .height = 25                   // altura padrão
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

    kernel_process.fd_table[STDOUT] = &fstdout;
    kernel_process.fd_table[STDERR] = &fstdout;

    current_process = kernel_process;
}