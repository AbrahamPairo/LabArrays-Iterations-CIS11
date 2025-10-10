; manager.asm — CIS-11 — Arrays & Iteration
; Professor Peralta, Fall 2025
; Handles input, array storage, reversal, and mean calculation.
; Fully stack-aligned, and values are stored correctly before echo.

        default rel
        global  manager

        extern  printf
        extern  scanf
        extern  display_array
        extern  reverse     ; from reverse.cpp (extern "C")

section .data
fmt_intro:      db "This program will reverse your array of integers.",10, \
                   "Enter a sequence of long integers separated by the enter key (one integer per line). Enter 'q' to quit.",10,0
fmt_enter:      db "Enter the next integer: ",0
fmt_scan:       db "%ld",0
fmt_echo:       db "You entered: %ld",10,0
fmt_done:       db "You've entered nonsense. Assuming you are done!",10,10,0
fmt_before:     db "These numbers were received and placed into the array:",10,0
fmt_after:      db "After the reverse function, these are the numbers of the array in their new order:",10,0
fmt_stats:      db 10,"You entered %ld total numbers and their mean is %ld.",10, \
                   "The mean will now be returned to the main function.",10,0

section .text
manager:
    push rbp
    mov  rbp, rsp

    ; Save callee-saved registers
    push rbx
    push r12
    push r13

    ; Allocate locals: 800 bytes array + 8 bytes temp = 808
    ; After 3 pushes, rsp is 8 mod 16. Subtracting 808 keeps it aligned (0 mod 16).
    sub  rsp, 808

    xor  r12, r12      ; count = 0
    xor  r13, r13      ; sum = 0

    ; Intro text
    lea  rdi, [rel fmt_intro]
    xor  eax, eax
    call printf

.read_loop:
    ; Prompt user
    lea  rdi, [rel fmt_enter]
    xor  eax, eax
    call printf

    ; scanf("%ld", &temp)
    lea  rdi, [rel fmt_scan]
    lea  rsi, [rbp-808]     ; temp variable
    xor  eax, eax
    call scanf
    cmp  eax, 1
    jne  .done_input

    ; rax = input value
    mov  rax, [rbp-808]

    ; ---- Store before echo ----
    mov  rbx, r12            ; rbx = count
    shl  rbx, 3              ; multiply count by 8
    mov  [rbp-800 + rbx], rax ; arr[count] = value
    add  r13, rax             ; sum += value
    inc  r12                  ; count++

    ; Echo user input AFTER storing
    mov  rsi, rax
    lea  rdi, [rel fmt_echo]
    xor  eax, eax
    call printf

    ; Limit to 100 integers
    cmp  r12, 100
    jl   .read_loop
    jmp  .done_input

.done_input:
    lea  rdi, [rel fmt_done]
    xor  eax, eax
    call printf

    ; Display original array
    lea  rdi, [rel fmt_before]
    xor  eax, eax
    call printf

    lea  rdi, [rbp-800]
    mov  rsi, r12
    call display_array

    ; Reverse array
    lea  rdi, [rbp-800]
    mov  rsi, r12
    call reverse

    ; Display reversed array
    lea  rdi, [rel fmt_after]
    xor  eax, eax
    call printf

    lea  rdi, [rbp-800]
    mov  rsi, r12
    call display_array

    ; Compute integer mean
    test r12, r12
    jz   .mean_zero
    mov  rax, r13
    cqo
    idiv r12                ; rax = mean
    jmp  .have_mean
.mean_zero:
    xor  rax, rax
.have_mean:
    mov  [rbp-808], rax     ; store mean temporarily

    mov  rdx, rax           ; mean
    mov  rsi, r12           ; count
    lea  rdi, [rel fmt_stats]
    xor  eax, eax
    call printf

    mov  rax, [rbp-808]     ; restore mean for return

    ; Clean up and return
    add  rsp, 808
    pop  r13
    pop  r12
    pop  rbx
    leave
    ret

