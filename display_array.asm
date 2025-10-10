; display_array.asm — prints array elements neatly, safe and aligned
; void display_array(long* arr, long count)

        default rel
        global  display_array
        extern  printf

section .data
fmt_first:  db "%ld",0
fmt_next:   db ", %ld",0
fmt_nl:     db 10,0

section .text
display_array:
    push rbp
    mov  rbp, rsp
    push rbx
    push r12
    push r13              ; save i (loop index) safely
    sub  rsp, 8           ; keep stack 16-byte aligned

    mov  rbx, rdi         ; arr*
    mov  r12, rsi         ; count
    xor  r13, r13         ; i = 0

    cmp  r12, 0
    jle  .print_nl

.loop:
    mov  rax, [rbx + r13*8]

    cmp  r13, 0
    jne  .print_next

    mov  rsi, rax
    lea  rdi, [rel fmt_first]
    xor  eax, eax
    call printf
    jmp  .after

.print_next:
    mov  rsi, rax
    lea  rdi, [rel fmt_next]
    xor  eax, eax
    call printf

.after:
    inc  r13
    cmp  r13, r12
    jl   .loop

.print_nl:
    lea  rdi, [rel fmt_nl]
    xor  eax, eax
    call printf

    add  rsp, 8
    pop  r13
    pop  r12
    pop  rbx
    leave
    ret

