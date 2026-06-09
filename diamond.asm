section .data
    star db "*"
    space db " "
    newline db 10
    prompt db "Enter the size of the diamond: "
    prompt_len equ $ - prompt
    error_msg db "Invalid input. Please enter a positive integer.", 10
    error_msg_len equ $ - error_msg

section .bss
    input_resv resb 20
section .text
    global _start

_start:
    mov rax, 1
    mov rdi, 1
    mov rsi, prompt
    mov rdx, prompt_len
    syscall

    mov rax, 0
    mov rdi, 0
    mov rsi, input_resv
    mov rdx, 20
    syscall
    mov r8, rax  ; Store the number of bytes read in r8

    cmp r8, 1  ; includes newline  
    jle invalid_input

    mov rsi, input_resv
    mov rcx, 0
    mov r9, 0

str_to_int:
    movzx rax, byte [rsi + r9]
    cmp al, 10
    je int_done
    cmp al, '0'
    jl invalid_input
    cmp al, '9'
    jg invalid_input
    sub al, '0'
    imul rcx, rcx, 10 ; rcx*10
    add rcx, rax      ; rcx + current digit
    inc r9
    jmp str_to_int

int_done:
    cmp rcx, 0
    je invalid_input
    mov r10, rcx ; r10 = height
    mov r15, r10 ; r15 = n - n//2
    shr r15,1  ; r15 = n//2
    neg r15     ; -(n//2)
    add r15, r10  ; r15 = n-n//2
    mov r13, 0 ; r13 = i

top_row:
    cmp r13, r15 ; for range
    jge bottom_start ; >= n//2
    mov r14, r10 ; spaces for this row (r14 = n - (i +1))  
    sub r14, r13 
    dec r14

top_spaces:
    cmp r14, 0 
    jle top_stars ; space printed
    push r13
    push r14
    mov rax, 1
    mov rdi, 1
    mov rsi, space
    mov rdx, 1
    syscall
    pop r14
    pop r13
    dec r14
    jmp top_spaces

top_stars:
    mov r14, r13 
    imul r14, r14, 2 ; r14 = 2*i
    inc r14 ; r14 = 2*i + 1 

top_print_stars:
    cmp r14, 0
    jle top_newline
    push r13
    push r14
    mov rax, 1
    mov rdi, 1
    mov rsi, star
    mov rdx, 1
    syscall
    pop r14
    pop r13
    dec r14
    jmp top_print_stars

top_newline:
    push r13
    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall
    pop r13
    inc r13
    jmp top_row

bottom_start:
    mov r13, r15            ; r13 = n - n//2
    test r10, 1             ; is n odd?
    jnz odd_start
    dec r13                 ; even: start = r15 - 1
    jmp bottom_row
odd_start:
    sub r13, 2              ; odd: start = r15 - 2

bottom_row:
    cmp r13, 0
    jl done ; < 0
    mov r14, r10
    sub r14, r13
    dec r14 ; (r14 = n - (i + 1))

bottom_space:
    cmp r14, 0
    jle bottom_stars
    push r13
    push r14
    mov rax, 1
    mov rdi, 1
    mov rsi, space
    mov rdx, 1
    syscall
    pop r14
    pop r13
    dec r14
    jmp bottom_space

bottom_stars:
    mov r14, r13
    imul r14, r14, 2
    inc r14                 ; stars = 2i + 1

bottom_star:
    cmp r14, 0
    jle bottom_newline
    push r13
    push r14
    mov rax, 1
    mov rdi, 1
    mov rsi, star
    mov rdx, 1
    syscall
    pop r14
    pop r13
    dec r14
    jmp bottom_star

bottom_newline:
    push r13
    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall
    pop r13
    dec r13   ; decrement i cuz its reverse
    jmp bottom_row

done:
    mov rax, 60         ; syscall: exit
    xor rdi, rdi        ; status: 0
    syscall

invalid_input:
    mov rax, 1
    mov rdi, 1
    mov rsi, error_msg
    mov rdx, error_msg_len
    syscall
    mov rax, 60
    mov rdi, 1
    syscall