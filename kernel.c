extern void print_char(char);
extern unsigned short cursor_pos;

void print(const char *msg) {
    while(*msg != 0) {
        if (*msg == '\n') {
            // (cursor_pos + 80) - vai para proxima linha - cada linha -> 80 colunas
            // (cursor_pos % 80) - volta para a primeira posição daquela linha
            cursor_pos = (cursor_pos + 80) - (cursor_pos % 80);
        }
        else {
            print_char(*msg);
        }
        msg++;
    }
}

void kmain() {
    print("carregando kernel do sistema...\n");
    while(1);
}