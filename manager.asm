; manager.asm
; long manager(void)

default rel

%define ARR_CAP    128
%define ARR_BYTES  (ARR_CAP*8)

section .data
intro1:      db "This program will reverse your array of integers.",10
len_intro1:  equ $-intro1
intro2:      db "Enter a sequence of long integers separated by the enter key (one integer per line). Enter 'q' to quit.",10
len_intro2:  equ $-intro2

prompt:      db "Enter the next integer: ",0
echo_pfx:    db "You entered: ",0

nonsense:    db "You've entered nonsense. Assuming you are done!",10
len_non:     equ $-nonsense

received:    db 10,"These numbers were received and placed into the array:",10
len_rcv:     equ $-received
after_rev:   db 10,"After the reverse function, these are the numbers of the array in their new order:",10
len_arev:    equ $-after_rev

you_entered: db 10,"You entered ",0
totalsfx:    db " total numbers and their mean is ",0
mean_note:   db ".",10,"The mean will now be returned to the main function.",10,0

nl:          db 10
onebyte:     db 0

section .text
global manager
extern display_array
extern reverse
extern libPuhfessorP_printSignedInteger64

; puts_cstr(rdi=cstr)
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

manager:
    ; prologue
    push rbp
    mov  rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15

    ; intro banners (write syscalls; strings are not NUL-terminated here)
    mov  rax, 1
    mov  rdi, 1
    mov  rsi, intro1
    mov  rdx, len_intro1
    syscall
    mov  rax, 1
    mov  rdi, 1
    mov  rsi, intro2
    mov  rdx, len_intro2
    syscall

    ; stack array for numbers
    sub  rsp, ARR_BYTES
    mov  r12, rsp         ; r12 = base of array
    xor  r13, r13         ; r13 = count
    xor  r15, r15         ; r15 = nonsense_already_printed (0/1)

.read_number:
    ; prompt (C-string)
    lea  rdi, [rel prompt]
    call puts_cstr

    ; reset state for this integer
    xor  r14, r14         ; r14 = value
    xor  ebx, ebx         ; ebx = saw_digit (0/1)
    xor  edx, edx         ; edx = negative flag in dl (0/1)

.read_loop:
    ; read 1 byte into [onebyte]
    mov  rax, 0           ; read
    xor  rdi, rdi         ; stdin
    mov  rsi, onebyte
    mov  rdx, 1
    syscall
    cmp  rax, 0
    je   .finish_input    ; EOF

    mov  al, [onebyte]
    cmp  al, 10           ; newline?
    je   .line_end

    cmp  al, 'q'
    je   .nonsense_once

    cmp  al, '-'
    jne  .check_digit
    cmp  ebx, 0           ; '-' only before any digits
    jne  .nonsense_once
    mov  dl, 1            ; negative = 1
    jmp  .read_loop

.check_digit:
    cmp  al, '0'
    jb   .nonsense_once
    cmp  al, '9'
    ja   .nonsense_once
    ; value = value * 10 + (al - '0')
    imul r14, r14, 10
    movzx ecx, al
    sub  ecx, '0'
    add  r14, rcx
    mov  ebx, 1           ; saw a digit
    jmp  .read_loop

.line_end:
    cmp  ebx, 0
    je   .read_number     ; blank line -> reprompt

    test dl, dl           ; apply sign if negative
    jz   .store_value
    neg  r14

.store_value:
    mov  [r12 + r13*8], r14

    ; echo "You entered: <value>\n"
    lea  rdi, [rel echo_pfx]
    call puts_cstr
    mov  rdi, [r12 + r13*8]
    call libPuhfessorP_printSignedInteger64
    mov  rax, 1
    mov  rdi, 1
    mov  rsi, nl
    mov  rdx, 1
    syscall

    inc  r13
    cmp  r13, ARR_CAP
    jb   .read_number
    jmp  .finish_input

.nonsense_once:
    cmp  r15, 0
    jne  .finish_input
    mov  rax, 1
    mov  rdi, 1
    mov  rsi, nonsense
    mov  rdx, len_non
    syscall
    mov  r15, 1
    jmp  .finish_input

.finish_input:
    ; show received
    mov  rax, 1
    mov  rdi, 1
    mov  rsi, received
    mov  rdx, len_rcv
    syscall
    mov  rdi, r12
    mov  rsi, r13
    call display_array

    ; reverse and show
    mov  rax, 1
    mov  rdi, 1
    mov  rsi, after_rev
    mov  rdx, len_arev
    syscall
    mov  rdi, r12
    mov  rsi, r13
    call reverse
    mov  rdi, r12
    mov  rsi, r13
    call display_array

    ; compute mean: integer division
    xor  rax, rax
    xor  rcx, rcx       ; i
    xor  rdx, rdx
.sumloop:
    cmp  rcx, r13
    jge  .sumdone
    add  rax, [r12 + rcx*8]
    inc  rcx
    jmp  .sumloop
.sumdone:
    test r13, r13
    jz   .mean_zero
    cqo
    idiv r13
    jmp  .have_mean
.mean_zero:
    xor  rax, rax
.have_mean:
    mov  rbx, rax       ; save mean

    ; print: "You entered " <count> " total numbers and their mean is " <mean> ".\n..."
    lea  rdi, [rel you_entered]
    call puts_cstr
    mov  rdi, r13
    call libPuhfessorP_printSignedInteger64

    lea  rdi, [rel totalsfx]
    call puts_cstr
    mov  rdi, rbx
    call libPuhfessorP_printSignedInteger64

    lea  rdi, [rel mean_note]
    call puts_cstr

    mov  rax, rbx       ; return mean

    ; epilogue
    add  rsp, ARR_BYTES
    pop  r15
    pop  r14
    pop  r13
    pop  r12
    pop  rbx
    pop  rbp
    ret

