#include "interpreter.h"
#include "../include/stddef.h"
#include "command.h"


exec_t commandlist[] = {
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
        .identifier = "echo",
        .executor = exec_echo
    },
    {
        .identifier = "",
        .executor = NULL
    },
};