#include "tokens.h"

/**
 * gettokens 
 * 
 * Recebe uma string de comando e extrai os tokens (palavras únicas)
 * em uma matriz de palavras
 * Coloca uma palavra em cada posição - separação ocorre por espaços
 */
int gettokens(char *cmdstr, char tokens[MAX_TOKENS][MAX_TOKEN_LEN]) {
    int next = 0, i;
    while (*cmdstr) {
        // remover qualquer espaço do inicio
        while (*cmdstr == ' ') cmdstr++;
        
        // se chegou no final, não teve comando
        // sai do loop
        if (!*cmdstr) break;
        
        i = 0;

        // extrai token atual da string
        while (*cmdstr && *cmdstr != ' ' && i < MAX_TOKEN_LEN) {
            tokens[next][i++] = *cmdstr;
            cmdstr++;
        }
        tokens[next][i] = 0;    // marca como final de token
        next++;
    }
    return next;    // numero de tokens encontrados
}