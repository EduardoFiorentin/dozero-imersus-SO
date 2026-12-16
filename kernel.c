extern void print_char(char);

void print(const char *msg) {
    while(*msg != 0) {
        if (*msg == '\n') {
            print_char(10);
            print_char(13);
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