#include <stdarg.h>
#include "../../fs/fs.h"
#include "../../tty/tty.h"
#include "../../include/unistd.h"

#define MAX_BUFF 1024
#define MAX_STRLEN 500

extern void vga_putchar(char, int, int);
extern tty_t tty_default;

char buffer[MAX_BUFF];
int pos;

void print_char(char c) {
    buffer[pos++] = c;
}


void print_string(const char *str) {
    while (*str) {
        print_char(*str);
        str++;
    }
}


void print_int(int num) {
    char buffer[16];
    int i = 0;

    if (num == 0) {
        print_char('0');
        return;
    }

    if (num < 0) {
        print_char('-');
        num *= -1;
    }

    while (num > 0) {
        buffer[i++] = '0' + (num % 10);
        num /= 10;
    }

    while(i--) {
        print_char(buffer[i]);
    }
}

void print_hex(int num) {
    char buffer[16];
    char hex[] = {'0', '1', '2', '3', '4', '5', 
        '6', '7', '8', '9', 'a', 'b', 'c', 'd', 
        'e', 'f'};

    int remndr, i = 0;

    while (num > 15) {
        remndr = num % 16;
        num /= 16;
        buffer[i++] = hex[remndr];
    }
    buffer[i] = hex[num];

    while(i >= 0) {
        print_char(buffer[i--]);
    }

}

void print_float(double num, unsigned char nd) {
    if (num < 0) {
        print_char('-');
        num *= -1;
    }

    // impressão parte inteira
    int integer = (int) num;
    print_int(integer);

    print_char('.');

    // impressão decimal
    double frac = num - integer;
    
    for (int i = 0; i < nd; i++) {
        frac *= 10;
        int digit = (int)frac;
        print_char(digit + '0');
        frac -= digit;
    }
}

/**
 * Implementação de saída de dados em terminal
 * com formatação
 */
 void kprintf(char *fmt, ...) {
    va_list args;

    // começar a pegar argumentos depois do fmt
    va_start(args, fmt);

    // implement. da maquina de estados do print
    // -------------------------------------------

    // numero de casas decimais sendo usado
    unsigned char nd = 0;

    while(*fmt) {   // *fmt != '\0'
        // ler caractere seguinte
        if (*fmt == '%') {
            
            // avançar para o proximo char
            fmt++;

            // alterar config de formatação
            if (*fmt == '.') {
                fmt++;
                while (*fmt >= '0' && *fmt < '9') {
                    nd = nd * 10 + (*fmt - '0');
                    *fmt++;
                }
            }

            // impressão de digitos
            if (*fmt == 'd') {
                int val = va_arg(args, int);
                print_int(val);
            }

            // impressao de strings
            if (*fmt == 's') {
                char* val = va_arg(args, char*);
                print_string(val);
            }

            // impressao de floats
            if (*fmt == 'f') {
                double val = va_arg(args, double);
                // controle de casas decimais
                if (nd == 0) {
                    nd = 6;
                }
                print_float(val, nd);
                nd = 0;
            }

            // impressão de chars
            if (*fmt == 'c') {
                // como é arquitetura de 32 bits, só
                // da pra colocar e tirar da pilha
                // valores de 32 bits, mesmo que ocupe
                // menos
                char val = (char) va_arg(args, int);
                print_char(val);
            }

            // impressão de hexadecimal
            if (*fmt == 'x') {
                int val = va_arg(args, int);
                print_hex(val);
            }

            if (*fmt == '%') {
                print_char('%');
            }
        }

        // se for caractere normal 
        // (incluso '\n' e '\0') - tratados no tty
        else {
            print_char(*fmt);
        }
        fmt++;
    }

    write(STDOUT, buffer, pos);
    pos = 0;
    // reiniciar ponteiro dos argumentos
    va_end(args);
}


void kclear() {
    tty_clear(&tty_default);
}


char kgetc() {
    char buffer[1];
    tty_read(&tty_default, buffer, 1);
    return buffer[0];
}

void kputc(char c) {
    kprintf("%c", c);
}

char* kgets() {
    static char str[MAX_STRLEN], c;
    int i = 0;

    do {
        c = kgetc();
    
        if (c == '\b') i--;
        else if (c && c != '\n') str[i++] = c;

        if (i < 0)  i = 0;
        else if (c && c != '\n') kputc(c);

    } while (c != '\n');
    
    str[i] = 0;
    return str; 
}

