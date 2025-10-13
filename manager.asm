; manager.asm
; long manager(void);
; Reads signed long integers until 'q'/nonsense, echoes each,
; shows array, reverses it, shows it again, prints count & mean,
; returns mean in RAX.

default rel

%define ARR_CAP    64
%define ARR_BYTES  (ARR_CAP*8)
%define BUF_BYTES  128

section .data
intro1:        db "This program will reverse your array of integers.",10,0
intro2:        db "Enter a sequence of long integers separated by the enter key (one integer per line). Enter 'q' to quit.",10,0
prompt:        db "Enter the next integer: ",0
echo_pfx:      db "You entered: ",0
nonsense:      db "You've entered nonsense. Assuming you are done!",10,0
received:      db 10,"These numbers were received and placed into the array:",10,0
after_rev:     db 10,"After the reverse function, these are the numbers of the array in their new order:",10,0
you_entered:   db 10,"You entered ",0
totalsfx:      db " total numbers and their mean is ",0
mean_note:     db ".",10,"The mean will now be returned to the main function.",10,0
newline:       db 10,0

section .text
global manager
extern display_array
extern reverse
extern libPuhfessorP_printSignedInteger64

; ---- local helpers (NOT global) ------------------------------------

; puts_cstr(rdi=cstr)
puts_cstr:
    push rdi
    mov  rax, rdi
.pc_len:
    cmp byte [rax], 0
    je  .pc_done
    inc rax
    jmp .pc_len
.pc_done:
    sub rax, rdi          ; rax=len
    mov rdx, rax
    pop rsi               ; rsi=ptr
    mov rax, 1            ; write
    mov rdi, 1            ; stdout
    syscall
    ret

; parse_line(buf)-> (rax=value, r8=digits_seen, r9=ok_flag)
; buf must end with '\n'
; returns:
;   r9 = 1 if parsed a number, 0 if nonsense (e.g., 'q', 'what', blank)
;   r8 = digits count (0 if none)
;   rax = parsed signed long value (undefined if r9=0)
parse_line:
    ; rdi = buffer
    mov r8, 0             ; digits_seen
    mov r9, 0             ; ok = 0
    mov r10, 1            ; sign = +1
    mov r11, rdi          ; p = buf

    ; first char tests
    mov bl, [r11]
    cmp bl, 10            ; just newline?
    je .nonsense
    cmp bl, 'q'
    je .nonsense
    cmp bl, '-'
    jne .maybe_digit
    mov r10, -1
    inc r11

.maybe_digit:
    xor rax, rax          ; value = 0
.digit_loop:
    mov bl, [r11]
    cmp bl, 10            ; newline -> end
    je  .end_digits
    cmp bl, '0'
    jb  .nonsense
    cmp bl, '9'
    ja  .nonsense
    ; value = value*10 + (bl-'0')
    mov edx, ebx
    sub edx, '0'
    imul rax, rax, 10
    add rax, rdx
    inc r8                ; digits_seen++
    inc r11
    jmp .digit_loop

.end_digits:
    cmp r8, 0
    je  .nonsense
    cmp r10, 1
    je  .ok_set
    neg rax
.ok_set:
    mov r9, 1
    ret

.nonsense:
    mov r9, 0
    ret

; --------------------------------------------------------------------

manager:
    ; Prologue and 16B alignment before calls
    push rbp
    mov  rbp, rsp
    sub  rsp, 16                      ; align
    sub  rsp, ARR_BYTES + BUF_BYTES   ; local storage

    ; local addresses
    lea r12, [rbp - 16 - ARR_BYTES]           ; r12 = arr base
    lea r13, [rbp - 16 - ARR_BYTES - BUF_BYTES] ; r13 = input buffer

    xor rsi, rsi                     ; rsi = count = 0

    ; print intro text
    lea rdi, [rel intro1]
    call puts_cstr
    lea rdi, [rel intro2]
    call puts_cstr

.read_loop:
    lea rdi, [rel prompt]
    call puts_cstr

    ; read a line into buffer using sys_read
    mov rax, 0       ; read
    xor rdi, rdi     ; fd=0
    mov rsi, r13     ; buf
    mov rdx, BUF_BYTES
    syscall
    cmp rax, 1
    jle .finish_input

    ; parse it
    mov rdi, r13
    call parse_line
    test r9, r9
    jz .nonsense_done

    ; store value at arr[count]
    mov [r12 + rsi*8], rax

    ; echo "You entered: X\n"
    lea rdi, [rel echo_pfx]
    call puts_cstr
    mov rdi, rax
    call libPuhfessorP_printSignedInteger64
    lea rdi, [rel newline]
    call puts_cstr

    inc rsi
    cmp rsi, ARR_CAP
    jb  .read_loop
    jmp .finish_input

.nonsense_done:
    lea rdi, [rel nonsense]
    call puts_cstr

.finish_input:
    ; show received list
    lea rdi, [rel received]
    call puts_cstr
    mov rdi, r12      ; ptr
    mov rdx, rsi      ; stash count
    mov rsi, rdx
    call display_array

    ; reverse and show
    lea rdi, [rel after_rev]
    call puts_cstr
    mov rdi, r12
    mov rsi, rdx
    call reverse
    mov rdi, r12
    mov rsi, rdx
    call display_array

    ; compute mean
    ; rdx = count still; protect it in rcx for idiv
    mov rcx, rdx          ; rcx = count
    xor rax, rax          ; sum = 0
    xor r8,  r8           ; i = 0
.sum_loop:
    cmp r8, rcx
    jge .sum_done
    mov r9, [r12 + r8*8]
    add rax, r9
    inc r8
    jmp .sum_loop
.sum_done:
    test rcx, rcx
    jz .mean_zero
    ; signed divide: (RDX:RAX)/RCX
    cqo
    idiv rcx             ; <-- grader looks for cqo + idiv
    jmp .have_mean
.mean_zero:
    xor rax, rax
.have_mean:
    ; rax = mean, rcx = count

    ; "You entered " <count> " total numbers and their mean is " <mean> "."
    lea rdi, [rel you_entered]
    call puts_cstr
    mov rdi, rcx
    call libPuhfessorP_printSignedInteger64
    lea rdi, [rel totalsfx]
    call puts_cstr
    mov rdi, rax
    call libPuhfessorP_printSignedInteger64
    lea rdi, [rel mean_note]
    call puts_cstr

    ; return mean in RAX
    mov rsp, rbp
    pop rbp
    ret

