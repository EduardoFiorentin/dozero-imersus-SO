#pragma once 

/**
 * função write
 * descritor de arquivo que diz onde é pra escrever
 * um buffer de bytes (o que será escrito)
 * quantidade de bytes (caracteres) 
 */
int write(int, char*, int);


/**
 * função read
 * recebe:
 *  file descriptor (de onde será lido)
 *  buffer de bytes (para onde os dados lidos vão)
 *  quantidade de bytes a ser lido
 */
int read(int, char*, int);