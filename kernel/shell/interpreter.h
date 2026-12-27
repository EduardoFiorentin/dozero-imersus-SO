#pragma once 

#include <stdint.h>
#include "tokens.h"

#define MAX_ARGS 17

typedef struct {
    char *identifier;
    uint8_t argc;
    char *argv[MAX_ARGS];
} command_t;

typedef struct {
    char *identifier;
    void (*executor)(uint8_t argc, char *argv[MAX_ARGS]);
} exec_t;

/**
 * decode
 * 
 * Converte uma lista de tokens em um command_t
 */
void decode(char tokens[MAX_TOKENS][MAX_TOKEN_LEN], command_t *command, int numtokens);

/**
 * execute 
 * 
 * Chama a execução de um comando
 * - se identificado como comando interno - executa
 * - se não: tenta carregar programa externo ao kshell
 */
int execute (command_t command);

/**
 * load
 * 
 * Comando que carrega programa externo ao shell
 * para execução
 */
int load(command_t command);


/**
 * run
 * 
 * recebe o comando completo digitado pelo usuário
 * 
 * orquestra o pipeline de execução de comando
 * chama decode, execute e load
 */
int run(char* cmdstr);