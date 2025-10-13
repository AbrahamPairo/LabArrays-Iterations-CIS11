; display_array(long* numbers, long count)
; Prints: v0, v1, v2, ... v{n-1}\n using Prof's integer printer

global display_array
extern libPuhfessorP_printSignedInteger64
extern printf

section .rodata
fmt_comma:  db ", ",0
fmt_nl:     db 10,0

section .text
display_array:
    ; rdi = numbers*, rsi = count
    push rbp
    mov  rbp, rsp
    push rbx

    xor  rbx, rbx               ; i = 0
    test rsi, rsi
    jz   .done_line

.loop:
    mov  rax, [rdi + rbx*8]     ; load numbers[i]
    mov  rdi, rax
    call libPuhfessorP_printSignedInteger64

    inc  rbx
    cmp  rbx, rsi
    je   .done_line

    lea  rdi, [rel fmt_comma]
    xor  eax, eax
    call printf
    jmp  .loop

.done_line:
    lea  rdi, [rel fmt_nl]
    xor  eax, eax
    call printf

    pop  rbx
    pop  rbp
    ret

