.intel_syntax noprefix

.global _start

.section .bss
input:
    .skip 8096
    .equ input_len, . - input
freqs:
    .skip 12 # 2 * 6 u16
    .equ freqs_len, . - freqs

.section .text
_start:
    .equ p_input r8
    lea p_input, [rip + input]
    lea r9, [rip + freqs] # freq base address

    mov rax, 0
    mov rdi, 0
    mov rsi, r8
    mov rdx, offset input_len
    syscall

    xor r10, r10 # nonzero mask
    lea r11, [r8 + rax] # bytes read, end address

    # Preload constants into registers for cmov
    mov r12d, 0
    mov r13d, 1
    mov r14d, 2
    mov r15d, 3
    mov edi,  4
    mov edx,  5
    xor rcx, rcx
loop_input:
    cmp rsi, r11
    jge loop_end
    movzx eax, byte ptr [rsi]
    inc rsi

    # index into freq count
    mov ebx, -1
    cmp al, 'o'; cmove ebx, r12d # 0
    cmp al, 'y'; cmove ebx, r13d # 1
    cmp al, 'g'; cmove ebx, r14d # 2
    cmp al, 'b'; cmove ebx, r15d # 3
    cmp al, 'v'; cmove ebx, edi  # 4
    cmp al, 'r'; cmove ebx, edx  # 5
    # skip invalid char
    cmp ebx, -1
    je loop_input
    bts r10d, ebx
    inc word ptr [r9 + rbx*2] # increment freq count
    jmp loop_input
loop_end:
    bsf eax, r10d; # eax = n trailing zeroes
    popcnt ecx, r10d; mov ebx, 6; sub ebx, ecx # ebx = n zeroes

    xor r10, r10 # sum
    xor rbp, rbp # zero
    # sum += max(0, freq[i]-1) for i [0..5]
    movzx r11d, word ptr [r9 + 0*2]; sub r11, 1; cmp r11, 0; cmovl r11, rbp; add r10, r11 
    movzx r12d, word ptr [r9 + 1*2]; sub r12, 1; cmp r12, 0; cmovl r12, rbp; add r10, r12 
    movzx r13d, word ptr [r9 + 2*2]; sub r13, 1; cmp r13, 0; cmovl r13, rbp; add r10, r13
    movzx r14d, word ptr [r9 + 3*2]; sub r14, 1; cmp r14, 0; cmovl r14, rbp; add r10, r14
    movzx r15d, word ptr [r9 + 4*2]; sub r15, 1; cmp r15, 0; cmovl r15, rbp; add r10, r15
    # sum += max(0, freq[0]) for r
    movzx cx, word ptr [r9 + 5*2]; cmp rcx, 0; cmovl rcx, rbp; add r10, rcx
    imul r10d, 6
    # eax = 5 * (6 - n zeroes - 1) - n zeroes + trailing
    mov r11, 6; sub r11d, ebx; sub r11, 1; # (6 - n zeroes - 1)
    imul ecx, r11d, 5 
    sub ecx, ebx
    add eax, ecx
    add eax, r10d
# print number in eax
print_res:
    lea rsi, [r8 + 64] # end of 64 char output
    mov byte ptr [rsi], 10 # trailing newline
    mov r12, 1 # char count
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
