#include "interpreter.h"
#include "../include/stddef.h"
#include "command.h"


exec_t commandList[] = {
    {
        .identifier = "clear",
        .executor = exec_clear
    },
    {
        .identifier = "version",
        .executor = exec_version
    },
    {
        .identifier = "setcolor",
        .executor = exec_setcolor
    },
    {
        .executor = "echo",
        .identifier = exec_echo
    },
    {
        .identifier = "",
        .executor = NULL
    },
};