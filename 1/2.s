.intel_syntax noprefix

.global _start

.text
_start:
    lea r8, [rip + input]
    lea r9, [rip + freqs] # freq base address

    mov rax, 0
    mov rdi, 0
    mov rsi, r8
    mov rdx, offset input_len
    syscall

    xor r14, r14 # accumulated num
    lea r15, [r8 + rax] # bytes read, end address
read_loop:
    cmp rsi, r15
    je done_input
    movzx eax, byte ptr [rsi]
    inc rsi
    cmp rax, 10  # == \n
    je num_parsed
    sub rax, '0'   
    imul r14, r14, 10
    add r14, rax
    jmp read_loop
num_parsed:
    inc word ptr [r9 + r14*2] # inc freqs[r14]
    xor r14, r14
    jmp read_loop
done_input:
    xor r12, r12 # pfreq
    mov r13d, 0xFFFF # min
    xor r14, r14 # min index
    xor r15, r15 # min count
    mov rbp, 1   # min mul acc
min_loop:
    cmp r12, offset freqs_len
    jge min_iter_done
    movzx eax, word ptr [r9 + r12] # read freqs[r12]
    cmp eax, 0
    je skip_zero_elem
    cmp eax, r13d
    jl min_swap
skip_zero_elem:
    add r12, 2
    jmp min_loop
min_swap:
    mov r13d, eax
    mov r14, r12
    add r12, 2
    jmp min_loop
min_iter_done:
    mov word ptr [r9 + r14], 0 # freqs[r14] = 0
    shr r14, 1 # convert byte offset to dword offset
    imul rbp, r14
    inc r15
    cmp r15, 3
    je min_done
    mov r13, 0xFFFF # reset old min
    xor r12, r12 # loop counter
    jmp min_loop
min_done:
    lea rsi, [r8 + 64] # end of 64 char output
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
