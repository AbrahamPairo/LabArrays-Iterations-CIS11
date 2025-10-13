; display_array.asm
; void display_array(signed long* ptr, long count)
; Prints:  n0, n1, n2, ... \n
; Uses libPuhfessorP_printSignedInteger64 for the numbers.

default rel
section .data
comma_space: db ", ",0
newline:     db 10,0

section .text
global display_array
extern libPuhfessorP_printSignedInteger64

; local helpers (not global)
; rdi = cstr
puts_cstr:
    ; compute length
    mov rax, rdi
.len_loop:
    cmp byte [rax], 0
    je .len_done
    inc rax
    jmp .len_loop
.len_done:
    sub rax, rdi           ; rax = len
    mov rdx, rax           ; count
    mov rax, 1             ; write
    mov rdi, 1             ; stdout
    mov rsi, rdi           ; WRONG! fix: original ptr in rdi lost
    ; we'll fix by saving original rdi on stack before length.
    ret

; ---- corrected puts_cstr with save ----
; rdi=cstr
puts_cstr_fixed:
    push rdi               ; save ptr
    mov rax, rdi
.pl_len:
    cmp byte [rax], 0
    je .pl_done
    inc rax
    jmp .pl_len
.pl_done:
    sub rax, rdi           ; len
    mov rdx, rax
    pop rsi                ; rsi = ptr
    mov rax, 1             ; write
    mov rdi, 1             ; stdout
    syscall
    ret

display_array:
    push rbp
    mov  rbp, rsp
    push rbx               ; preserve callee-saved
    ; after two pushes => still 16B aligned for calls

    mov rbx, rdi           ; base pointer
    xor rcx, rcx           ; i = 0

.loop:
    cmp rcx, rsi
    jge .done
    ; print number
    mov rdi, [rbx + rcx*8]
    call libPuhfessorP_printSignedInteger64

    inc rcx
    cmp rcx, rsi
    jge .line_end
    ; print ", "
    lea rdi, [rel comma_space]
    call puts_cstr_fixed
    jmp .loop

.line_end:
    lea rdi, [rel newline]
    call puts_cstr_fixed

.done:
    pop rbx
    pop rbp
    ret

