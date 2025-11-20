bits 32
global _start
extern Kmain

_start:
    call Kmain

.hang:
    hlt
    jmp .hang
