.intel_syntax noprefix

.global _start

.section .bss
input:
    .skip 8096
    .equ input_len, . - input

.section .rodata
table:
    .byte 0, 4, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 5, 0, 0, 2, 0, 0, 0
    .equ table_len, . - table

.section .text
_start:
    lea r8, [rip + input]
    lea r9, [rip + table] # table base address

    mov rax, 0
    mov rdi, 0
    mov rsi, r8
    mov rdx, offset input_len
    syscall

    xor r11, r11
    xor r12, r12 # ring pos
    mov r13, r13 # absolute pos
    lea r15, [r8 + rax - 1] # bytes read, end address
loop:
    cmp rsi, r15
    je loop_end
    movzx eax, byte ptr [rsi]
    inc rsi
    sub al, 'a' 
    add rax, r9
    movzx ecx, byte ptr [rax] # get target from table
    mov eax, ecx
    sub eax, r12d # target - ring pos [-5..5]
    lea edx, [rax + 6] # negative case (map it to positive)
    cmp eax, 0 
    cmovg edx, eax # positive case, use it directly
    add r13d, edx # advance absolute pos
    mov r12d, ecx # update ring pos
    inc r11
    #cmp r11, 6
    #je loop_end
    jmp loop
loop_end:
print_res:
    lea rsi, [r8 + 64] # end of 64 char output
    mov byte ptr [rsi], 10 # trailing newline
    mov r12, 1 # char count
    mov rax, r13
    mov rbx, 10
print_loop:
    xor rdx, rdx
    div rbx
    add rdx, '0'
    dec rsi
    mov byte ptr [rsi], dl
    inc r12
    cmp rax, 0
    jne print_loop

    # sys_write(1, rsi, r12)
    mov rax, 1
    mov rdi, 1
    mov rdx, r12
    syscall
    
    mov rax, 60
    xor rdi, rdi
    syscall
