.intel_syntax noprefix

.global _start

.text
_start:
    mov rax, 0
    mov rdi, 0
    lea rsi, [rip + input]
    mov rdx, offset input_len
    syscall

    xor r12, r12 # loop counter
    xor r14, r14 # accumulated num
    mov r15, rax # bytes read
read_loop:
    cmp r12, r15
    je done_input
    inc r12
    movzx eax, byte ptr [rsi]
    inc rsi
    cmp rax, 10  # == \n
    je num_parsed
    sub rax, '0'   
    imul r14, r14, 10
    add r14, rax
    jmp read_loop
num_parsed:
    inc word ptr [freqs + r14*2]
    xor r14, r14
    jmp read_loop
done_input:
    xor r12, r12 # pfreq
    xor r13, r13 # max
    xor r14, r14 # max index
    xor r15, r15 # max count
    mov rbp, 1   # max mul acc
max_loop:
    cmp r12, offset freqs_len
    jge max_iter_done
    movzx eax, word ptr [freqs + r12]
    cmp eax, r13d
    jg max_swap
    add r12, 2
    jmp max_loop
max_swap:
    mov r13d, eax
    mov r14, r12
    add r12, 2
    jmp max_loop
max_iter_done:
    mov word ptr [freqs + r14], 0
    shr r14, 1 # convert byte offset to dword offset
    imul rbp, r14
    inc r15
    cmp r15, 3
    je max_done
    xor r13, r13 # clear old max
    xor r12, r12 # loop counter
    jmp max_loop
max_done:
    lea rsi, [rip + input + 64] 
    mov byte ptr [rsi], 10 # trailing newline
    mov r12, 1 # char count
    mov rax, rbp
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

.bss
input:
    .skip 8096
    .equ input_len, . - input
freqs:
    .skip 2000
    .equ freqs_len, . - freqs
