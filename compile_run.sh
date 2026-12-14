#!/bin/bash

nasm -f bin psyco_bootloader.asm -o boot.bin && \
objdump -D -b binary -mi386 boot.bin > file.txt && \
qemu-system-i386 -drive format=raw,file=./boot.bin