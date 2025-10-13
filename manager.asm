; ===============================================================
; Program: manager.asm
; Author: Abraham Pairo
; Course: CIS-11
; Description: Handles input/output, reverses array, computes mean
; ===============================================================

global manager
extern display_array
extern reverse
extern libPuhfessorP_inputSignedInteger64
extern libPuhfessorP_printSignedInteger64

section .data
msg_intro        db "This program will reverse your array of integers.", 10, 0
msg_prompt       db "Enter the next integer (q to quit): ", 0
msg_done         db "You've entered nonsense. Assuming you are done!", 10, 0
msg_received     db "These numbers were received and placed into the array:", 10, 0
msg_reversed     db "After the reverse function, here are the numbers in new order:", 10, 0
msg_mean1        db "You entered %ld total numbers and their mean is %ld.", 10, 0
msg_mean2        db "The mean will now be returned to the main function.", 10, 0

section .text

manager:
    push rbp
    mov rbp, rsp
    sub rsp, 1024                 ; reserve stack space for array
    mov rbx, rsp                  ; rbx points to array start

    xor rcx, rcx                  ; counter
    xor rax, rax                  ; sum accumulator

start_input:
    mov rdi, msg_prompt
    call libPuhfessorP_printSignedInteger64

    call libPuhfessorP_inputSignedInteger64  ; get number

    cmp rax, 'q'                  ; check quit
    je done_input
    cmp rax, 'Q'
    je done_input

    mov [rbx + rcx*8], rax        ; store number in array
    add rcx, 1
    jmp start_input

done_input:
    mov rdi, msg_done
    call libPuhfessorP_printSignedInteger64

    mov rdi, msg_received
    call libPuhfessorP_printSignedInteger64

    mov rdi, rbx
    mov rsi, rcx
    call display_array

    mov rdi, rbx
    mov rsi, rcx
    call reverse

    mov rdi, msg_reversed
    call libPuhfessorP_printSignedInteger64

    mov rdi, rbx
    mov rsi, rcx
    call display_array

    xor rax, rax
    xor rdx, rdx
    xor r8, r8

calc_sum:
    cmp r8, rcx
    jge calc_mean
    add rax, [rbx + r8*8]
    inc r8
    jmp calc_sum

calc_mean:
    cqo
    idiv rcx
    mov r12, rax      ; mean result

    mov rdi, msg_mean1
    call libPuhfessorP_printSignedInteger64

    mov rdi, msg_mean2
    call libPuhfessorP_printSignedInteger64

    mov rax, r12

    leave
    ret

