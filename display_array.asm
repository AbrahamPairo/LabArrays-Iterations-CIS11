; ===============================================================
; Program: display_array.asm
; Author: Abraham Pairo
; Description: Displays the array contents
; ===============================================================

global display_array
extern libPuhfessorP_printSignedInteger64

section .text

display_array:
    push rbp
    mov rbp, rsp

    mov r8, 0
display_loop:
    cmp r8, rsi
    jge done_display

    mov rdi, [rdi + r8*8]
    call libPuhfessorP_printSignedInteger64
    inc r8
    jmp display_loop

done_display:
    pop rbp
    ret
