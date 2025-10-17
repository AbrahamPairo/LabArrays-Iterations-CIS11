; display_array.asm
; void display_array(signed long* ptr, long count)

default rel

section .data
comma_space: db ", ",0
newline:     db 10,0

section .text
global display_array
extern libPuhfessorP_printSignedInteger64

; puts_cstr(rdi=cstr) -> write(1, cstr, strlen)
puts_cstr:
    push rdi
    mov  rax, rdi
  .len:
    cmp  byte [rax], 0
    je   .got
    inc  rax
    jmp  .len
  .got:
    sub  rax, rdi         ; rax = len
    mov  rdx, rax
    pop  rsi              ; rsi = buf
    mov  rax, 1           ; write
    mov  rdi, 1           ; fd = stdout
    syscall
    ret

; rdi = ptr, rsi = count
display_array:
    push rbp
    mov  rbp, rsp
    push r12
    push r13
    push r14
    sub  rsp, 8           ; keep 16B alignment

    mov  r12, rdi         ; base
    mov  r13, rsi         ; count
    xor  r14, r14         ; i = 0

.loop:
    cmp  r14, r13
    jge  .newline_and_exit

    mov  rdi, [r12 + r14*8]
    call libPuhfessorP_printSignedInteger64

    inc  r14
    cmp  r14, r13
    jge  .newline_and_exit

    lea  rdi, [rel comma_space]
    call puts_cstr
    jmp  .loop

.newline_and_exit:
    lea  rdi, [rel newline]
    call puts_cstr

    add  rsp, 8
    pop  r14
    pop  r13
    pop  r12
    pop  rbp
    ret

