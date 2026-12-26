#include "../lib/include/kstdio.h"
#include "../init/init.h"
#include "../tty/tty.h"

extern tty_t tty_default;

void kmain() {
    
    kernel_init();
    
    int x = 1234;
    double y = 1234.1234;
    const char *msg = "Mensagem\n";
    
    kclear();
    tty_backgroundcolor(&tty_default, 11);
    tty_textcolor(&tty_default, 3);

    kprintf("Testando o kprintf\nVerificando os formatos:\n%d\n%x\n%f\n%.2f\n%s\n%c\n", x, x, y, y, msg, '!');
    kprintf("Testando print float: %.14f\n", y);
    kprintf("Teste");   
    while(1);
}