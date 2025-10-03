section .data
    buffer db 20 dup(0)
    buff_len equ $ - buffer

section .text
    global _start

; NOTE: IN THE FOLLOWING COMMENTS, '*' COULD 
; MEAN EITHER A MEMORY DEREFERENCE OR A MULTIPLICATION
; IT SHOULD BE CLEAR WITH CONTEXT

_start:

    ; read(0, buffer, buff_len)
    mov rax,0
    mov rdi,0
    mov rsi,buffer
    mov rdx,buff_len
    syscall

    ; now convert number to integer
    mov rsi, buffer  ; rsi points to buffer
    xor rax, rax        ; accumulator = 0

.convert1:
    movzx rcx, byte [rsi] ; load byte
    cmp rcx, 10           ; check for newline
    je .done1
    sub rcx, '0'          ; convert ASCII to digit
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .convert1

.done1:
    ; the input number is stored inside rax
    
;;;;;;;;;;;;;;;;; Task 1 : allocate memory ;;;;;;;;;;;;;;;;;;;;;
; Allocate memory for arr
; How to get arr?
; Two uses of the brk syscall (syscall number = 12)
; arr = brk(0);
; brk(arr + n*8); Why 8? Each element of arr is of 8 bytes.
    mov r10,rax ;r10=n
    mov rax,12 ;brk syscall
    mov rdi,0 
    syscall
    mov r12,rax ;r11=arr

    mov rax,r10 ;rax=n
    imul rax,8 ;rax=n*8
    add rax,r12 ;rax=arr+n*8
    mov rdi,rax
    mov rax,12
    syscall
;;;;;;;;;;;;;;;;;; Task 2 : Store local variables ;;;;;;;;;;;;;;;;;;;
; Store local variables (n and arr) in the stack
; Subtract 16 from the stack pointer to make space for them
; That is, rsp -= 16
; Now, *(rsp) = n
; *(rsp + 8) = arr
    sub rsp,16
    mov [rsp],r10 ;*rsp=n
    mov [rsp+8],r12 ;*(rsp+8)=arr
;;;;;;;;;;;;;;;;;;; Task 3 : For loop 1 ;;;;;;;;;;;;;;;
; Make space on the stack for i
; That is, rsp -= 8
; Note now, *(rsp) = i, *(rsp + 8) = n and *(rsp + 16) = arr
; Store 0 in i, that is *(rsp) = 0
    sub rsp,8 ;rsp-=8
    mov qword [rsp],0 ;*rsp=0

.for1Begin:
    ; Write code to jump to for1End if i >= n
    
    ; Do array[i] = 0
    ; *(*(rsp + 16) + i*8) = 0 (Why 8? Because each element of the array is of 8 bytes)

    ; load and increment i
    ; That is, *(rsp)++;
    ; Jump to for1Begin
    mov r12,[rsp] ;r12=i
    mov r13,[rsp+8] ;r13=n
    cmp r12,r13
    jge .for1End

    mov r14,[rsp+16] ;r14=arr
    mov rax,r12 ;rax=i
    imul rax,8 ;rax=8*i
    add r14,rax ;r14=arr+8*i
    mov qword [r14],0 ;arr[i]=0

    inc qword [rsp]
    jmp .for1Begin
    
.for1End:
; Restore stack, rsp += 8
    add rsp,8
;;;;;;;;;;;;;;;;;; Task 4 : For loop 2 ;;;;;;;;;;;;;;;;;;;;;
; Make space on the stack for i
; That is, rsp -= 8
; Note now, *(rsp) = i, *(rsp + 8) = n and *(rsp + 16) = arr
; Store 2 in i, that is *(rsp) = 2
    sub rsp,8
    mov qword [rsp],2 ;i=2

.for2Begin:
    ; Write code to jump to for2End if i >= n

    ; Write code to jump to else if array[i] != 0
    ; *(*(rsp + 16) + i*8) = array[i]
    mov r12,[rsp] ;r12=i
    mov r13,[rsp+8] ;r13=n
    cmp r12,r13
    jge .for2End

    mov r14,[rsp+16] ;r14=arr
    mov rax,r12 ;rax=i
    imul rax,8 ;rax=8*i
    mov r15,rax ;r15=8*i
    add r15,r14 ;r15=arr+8*i
    mov rcx,[r15] ;rcx=arr[i]
    cmp rcx,0
    jne .else
.if:
    ; Make space on the stack for j
    ; That is, rsp -= 8
    ; Note now, *(rsp) = j. *(rsp + 8) = i, *(rsp + 16) = n and *(rsp + 24) = arr
    ; Store i * 2 in j, that is *(rsp) = 2 * *(rsp + 8)
    sub rsp,8
    mov rax,[rsp+8] ;rax=i
    add rax,rax ;rax=i*2
    mov [rsp],rax ;j=i*2

    .innerForBegin:
        ; Write code to jump to innerForEnd if j >= n
        mov r12,[rsp] ;r12=j
        mov r13,[rsp+16] ;r13=n
        cmp r12,r13
        jge .innerForEnd

        ; Write code to jump to innerElse if array[j] != 0
        ; *(*(rsp + 24) + j * 8) = array[j]
        mov r14,[rsp+24] ;r14=arr
        mov rax,r12 ;rax=j
        imul rax,8 ;rax=8*j
        mov r15,rax ;r15=8*j
        add r15,r14 ;r15=arr+8*j
        mov rcx,[r15]
        cmp rcx,0
        jne .innerElse

        .innerIf:
        ; array[j] = i
        ; That is, *(*(rsp + 24) + j*8) = *(rsp + 8)
        mov rax,[rsp+8] ;rax=i
        mov [r15],rax ;arr[j]=rax=i

        .innerElse:
        ; Load and do j += i
        ; That is, *(rsp) += *(rsp + 8)
        ; Jump to innerForBegin
        mov rax,[rsp] ;rax=j
        add rax,[rsp+8] ;rax=j+i
        mov [rsp],rax ;j=j+i
        jmp .innerForBegin

    .innerForEnd:
    ; Restore the stack, rsp += 8
    add rsp,8

.else:
    ; load and increment i
    ; That is, *(rsp)++;
    ; Jump to for2Begin
    inc qword [rsp]
    jmp .for2Begin

.for2End:
; Restore stack, rsp += 8
    add rsp,8
;;;;;;;;;;;;;;;;;;; Task 5 : For loop 3 ;;;;;;;;;;;;;;;;;;;;;
; Make space on the stack for i
; That is, rsp -= 8
; Note now, *(rsp) = i, *(rsp + 8) = n and *(rsp + 16) = arr
; Store 2 in i, that is *(rsp) = 2
    sub rsp,8
    mov qword [rsp],2
.for3Begin:
; Write code to jump to for3End if i >= n
    mov r12,[rsp] ;r12=i
    mov r13,[rsp+8] ;r13=n
    cmp r12,r13
    jge .for3End
; rax = array[i]
; That is, rax = *(*(rsp + 16) + i*8)
    mov r14,[rsp+16] ;r14=arr
    mov rax,[rsp] ;rax=i
    imul rax,8 ;rax=8*i
    mov r15,rax
    add r15,r14
    mov rax,[r15] ;rax=arr[i]

    ; Prints the number stored in rax to stdout
    mov rdi, buffer + 20 ; Start from the end of the buffer
    mov rbx, 10          ; Base 10 for conversion
    mov rcx, 0           ; Digit count
.convert_loop:
    xor rdx, rdx         ; Clear rdx for division
    div rbx              ; rax = rax / 10, rdx = rax % 10
    add rdx, '0'         ; Convert digit to ASCII
    mov [rdi], dl        ; Store the digit in the buffer
    dec rdi              ; Move buffer pointer backwards    
    inc rcx              ; Increment digit count
    test rax, rax        ; Check if rax is zero
    jnz .convert_loop     ; If not zero, continue converting
    
    inc rdi
    mov rax, 1          ; syscall: write
    mov rsi, rdi        ; rsi points to the start of the string
    mov rdi, 1          ; file descriptor: stdout
    mov rdx, rcx        ; rdx is the number of digits
    syscall             ; Write the string to stdout


; load and increment i
; That is, *(rsp)++;
; Jump to for3Begin
    inc qword [rsp]
    jmp .for3Begin

.for3End:
; Restore stack, rsp += 8
    add rsp,8

    mov rax, 60
    xor rdi, rdi
    syscall