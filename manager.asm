; manager.asm
; Collects up to 100 int64s, quits on negative, displays, reverses, computes mean, returns it.

global  manager
extern  libPuhfessorP_inputSignedInteger64
extern  libPuhfessorP_printSignedInteger64
extern  display_array
extern  reverse
extern  printf

section .rodata
fmt_intro:    db "This program will reverse your array of integers.",10, \
                 "Enter one integer per line.",10, \
                 "Enter a negative number to quit.",10,10, 0
fmt_enter:    db "Enter the next integer: ",0
fmt_echo:     db "You entered: %ld",10,0
fmt_received: db 10,"These numbers were received and placed into the array:",10,0
fmt_after:    db "After the reverse function, these are the numbers of the array in their new order:",10,0
fmt_summary:  db 10,"You entered %ld total numbers and their mean is %ld.",10,0
fmt_return:   db "The mean will now be returned to the main function.",10,0

section .text
manager:
    ; ---- prologue ----
    push rbp
    mov  rbp, rsp
    push r12
    push r13
    push r14
    push r15

    sub  rsp, 816               ; 100*8 for array + padding
    xor  r12, r12               ; r12 = count
    xor  r13, r13               ; r13 = sum
    lea  r14, [rsp]             ; r14 = base pointer to array

    lea  rdi, [rel fmt_intro]
    xor  eax, eax
    call printf

.read_loop:
    lea  rdi, [rel fmt_enter]
    xor  eax, eax
    call printf

    call libPuhfessorP_inputSignedInteger64     ; rax = user integer

    ; negative (including INT64_MIN from non-int input) => stop without echoing
    cmp  rax, 0
    jl   .done_input

    ; echo entered value
    lea  rdi, [rel fmt_echo]
    mov  rsi, rax
    xor  eax, eax
    call printf

    ; store value and accumulate sum
    mov  [r14 + r12*8], rax
    add  r13, rax
    inc  r12
    cmp  r12, 100
    jl   .read_loop

.done_input:
    ; show numbers before reverse
    lea  rdi, [rel fmt_received]
    xor  eax, eax
    call printf

    mov  rdi, r14               ; numbers*
    mov  rsi, r12               ; count
    call display_array

    ; reverse then show again
    lea  rdi, [rel fmt_after]
    xor  eax, eax
    call printf

    mov  rdi, r14
    mov  rsi, r12
    call reverse

    mov  rdi, r14
    mov  rsi, r12
    call display_array

    ; mean = sum / count (guard zero)
    xor  r15, r15               ; r15 = mean
    test r12, r12
    jz   .print_and_return

    mov  rax, r13               ; dividend low
    cqo                         ; sign-extend into rdx
    idiv r12                    ; quotient -> rax
    mov  r15, rax

.print_and_return:
    lea  rdi, [rel fmt_summary]
    mov  rsi, r12               ; count
    mov  rdx, r15               ; mean
    xor  eax, eax
    call printf

    mov  rdi, r15
    call libPuhfessorP_printSignedInteger64

    lea  rdi, [rel fmt_return]
    xor  eax, eax
    call printf

    mov  rax, r15               ; return mean

    add  rsp, 816
    pop  r15
    pop  r14
    pop  r13
    pop  r12
    pop  rbp
    ret

