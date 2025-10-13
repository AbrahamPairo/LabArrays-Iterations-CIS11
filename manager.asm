; manager.asm
; long manager(void)

default rel

%define ARR_CAP    64
%define ARR_BYTES  (ARR_CAP*8)
%define BUF_BYTES  128

section .data
intro1:      db "This program will reverse your array of integers.",10,0
intro2:      db "Enter a sequence of long integers separated by the enter key (one integer per line). Enter 'q' to quit.",10,0
prompt:      db "Enter the next integer: ",0
echo_pfx:    db "You entered: ",0
nonsense:    db "You've entered nonsense. Assuming you are done!",10,0
received:    db 10,"These numbers were received and placed into the array:",10,0
after_rev:   db 10,"After the reverse function, these are the numbers of the array in their new order:",10,0
you_entered: db 10,"You entered ",0
totalsfx:    db " total numbers and their mean is ",0
mean_note:   db ".",10,"The mean will now be returned to the main function.",10,0
newline:     db 10,0

section .text
global manager
extern display_array
extern reverse
extern libPuhfessorP_printSignedInteger64

; puts_cstr(rdi=cstr) using write(1, buf, len)
puts_cstr:
    push rdi
    mov  rax, rdi
  .len:
    cmp  byte [rax], 0
    je   .got
    inc  rax
    jmp  .len
  .got:
    sub  rax, rdi
    mov  rdx, rax
    pop  rsi
    mov  rax, 1
    mov  rdi, 1
    syscall
    ret

; parse_line(buf) -> rax=value, r8=digits, r9=ok (1=good)
parse_line:
    mov  r8, 0
    xor  r9, r9
    mov  r10, 1               ; sign=+1
    mov  r11, rdi

    mov  dl, [r11]
    cmp  dl, 10               ; empty line
    je   .nope
    cmp  dl, 'q'
    je   .nope
    cmp  dl, '-'
    jne  .maybe
    mov  r10, -1
    inc  r11
.maybe:
    xor  rax, rax
.digits:
    mov  dl, [r11]
    cmp  dl, 10
    je   .enddigits
    cmp  dl, '0'
    jb   .nope
    cmp  dl, '9'
    ja   .nope
    movzx edx, dl             ; <- ensure upper bits are zero
    sub   edx, '0'
    imul  rax, rax, 10
    add   rax, rdx
    inc   r8
    inc   r11
    jmp  .digits
.enddigits:
    test r8, r8
    jz   .nope
    cmp  r10, 1
    je   .ok
    neg  rax
.ok:
    mov  r9, 1
    ret
.nope:
    xor  r9, r9
    ret

manager:
    push rbp
    mov  rbp, rsp
    ; preserve ALL callee-saved we will touch
    push rbx
    push r12
    push r13
    push r14
    push r15

    sub  rsp, ARR_BYTES + BUF_BYTES   ; keep 16B alignment

    lea  r13, [rsp]                   ; input buffer
    lea  r12, [rsp + BUF_BYTES]       ; array base
    xor  r14, r14                     ; count = 0
    xor  r15, r15                     ; printed_nonsense = 0

    lea  rdi, [rel intro1]
    call puts_cstr
    lea  rdi, [rel intro2]
    call puts_cstr

.read_loop:
    lea  rdi, [rel prompt]
    call puts_cstr

    ; read a line
    mov  rax, 0
    xor  rdi, rdi
    mov  rsi, r13
    mov  rdx, BUF_BYTES
    syscall
    cmp  rax, 1
    jle  .finish

    ; parse
    mov  rdi, r13
    call parse_line
    test r9, r9
    jz   .nonsense_once

    ; store first
    mov  [r12 + r14*8], rax

    ; echo line: "You entered: " <value> "\n"
    lea  rdi, [rel echo_pfx]
    call puts_cstr
    mov  rdi, [r12 + r14*8]   ; <- print exactly what we stored
    call libPuhfessorP_printSignedInteger64
    lea  rdi, [rel newline]
    call puts_cstr

    inc  r14
    cmp  r14, ARR_CAP
    jb   .read_loop
    jmp  .finish

.nonsense_once:
    cmp  r15, 0
    jne  .finish
    lea  rdi, [rel nonsense]
    call puts_cstr
    mov  r15, 1

.finish:
    lea  rdi, [rel received]
    call puts_cstr
    mov  rdi, r12
    mov  rsi, r14
    call display_array

    lea  rdi, [rel after_rev]
    call puts_cstr
    mov  rdi, r12
    mov  rsi, r14
    call reverse
    mov  rdi, r12
    mov  rsi, r14
    call display_array

    ; sum & mean
    xor  rax, rax
    xor  r8,  r8
.sum_loop:
    cmp  r8, r14
    jge  .sum_done
    mov  r9, [r12 + r8*8]
    add  rax, r9
    inc  r8
    jmp  .sum_loop
.sum_done:
    test r14, r14
    jz   .mean_zero
    cqo
    idiv r14                  ; mean in rax
    jmp  .have_mean
.mean_zero:
    xor  rax, rax
.have_mean:
    mov  rbx, rax             ; hold mean in callee-saved reg

    lea  rdi, [rel you_entered]
    call puts_cstr
    mov  rdi, r14
    call libPuhfessorP_printSignedInteger64
    lea  rdi, [rel totalsfx]
    call puts_cstr
    mov  rdi, rbx             ; print mean safely
    call libPuhfessorP_printSignedInteger64
    lea  rdi, [rel mean_note]
    call puts_cstr

    mov  rax, rbx             ; return mean

    add  rsp, ARR_BYTES + BUF_BYTES
    pop  r15
    pop  r14
    pop  r13
    pop  r12
    pop  rbx
    pop  rbp
    ret
