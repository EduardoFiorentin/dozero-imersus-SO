#include "interpreter.h"
#include "../include/stddef.h"
#include "../lib/include/kstring.h"


extern exec_t commandlist[];

void decode(char tokens[MAX_TOKENS][MAX_TOKEN_LEN], command_t *command, int numtokens) {
    command->identifier = "";
    for (int i = 0; i < numtokens; i++) {
        // token = token[i];
        if (i == 0) {
            command->identifier = tokens[i];
        }
        else {
            command->argv[i - 1] = tokens[i];
        }
    }
    command->argc = numtokens - 1;
}

int execute(command_t command) {
    exec_t exec;
    int found = 0, i = 0;

    while (!found && commandlist[i].executor != NULL) {
        found = strequals(commandlist[i].identifier, command.identifier);
        i++;
    }

    if (found) {
        commandlist[i-1].executor(command.argc, command.argv);
        return 1;
    }
    return load(command);
}

int load(command_t command) {
    return 0;
}

int run(char* cmdstr) {
    char tokens[MAX_TOKENS][MAX_TOKEN_LEN];
    command_t command;

    int numtokens = gettokens(cmdstr, tokens);
    decode(tokens, &command, numtokens);

    if (!execute(command)) {
        return 0;
    }
    return 1;
}