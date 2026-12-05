.intel_syntax noprefix

.global _start

.equ DIM 256

.section .bss
.align 16
input: .skip DIM*DIM
.equ input_len, . - input

.align 16
rows: .skip DIM*DIM / 8
.equ rows_len, . - rows

.section .text
_start:
    .equ p_input r8
    .equ p_rows r9
    .equ zero r14
    .equ one r15

    lea p_input,  [rip + input]
    lea p_rows,   [rip + rows]

    mov rax, 0
    mov rdi, 0
    mov rsi, p_input
    mov rdx, offset input_len
    syscall

    .equ i  r10 # loop counter
    .equ row r11 # row counter
    .equ n r12 # loop bound
    
    xor i, i
    xor row, row
    mov n, eax
loop_input:
    cmp i, n
    jge loop_input_end
    movzx eax, byte ptr [p_input + i]
    inc i

    # cond inc row count
    xor ebx, ebx
    cmp al, '\n' 
    cmove ebx, one
    add row, ebx

    cmp al, '#'
    jne loop_input

    lea eax, [p_rows + row*DIM/8] # row start
    mov ebx, dword ptr [eax]
    # load word into rdi
    mov ecx, ebx
    shr ecx, 6 # u32 coord
    lea rdi, [eax + ecx]
    # set bit
    mov ecx, ebx
    and ecx, 31 # bit cord
    mov edx, 1; shl edx, cl;
    # write back
    or dword ptr [eax + ecx], edx

    jmp loop_input
end_row:
    
loop_input_end:
    
    # TODO: loop over all rows:
    #   for each row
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
