#pragma once
#define MAX_TOKENS      17
#define MAX_TOKEN_LEN   100

int gettokens(char *cmdstr, char tokens[MAX_TOKENS][MAX_TOKEN_LEN]);