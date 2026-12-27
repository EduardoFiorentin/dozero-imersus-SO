#pragma once 

/**
 * strequals
 * 
 * compara se o conteúdo das strings é
 * igual - caractere a caractere
 * 
 * retorno:
 *  0 - strings diferentes
 *  1 - strings iguais
 */
int strequals(char* str1, char* str2);

/**
 * strlen
 * 
 * verifica o tamanho da string sem considerar
 * o caractere de final (\0)
 * 
 * retorno:
 *  numero de caracteres da string
 */
int strlen(char *str);