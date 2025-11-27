.MODEL SMALL
.STACK 1000H

.DATA
	number DB "00000$"


.CODE
	func PROC
	PUSH BP
	MOV BP, SP

	SUB SP, 2
L1:
	MOV AX, [BP+4]
	PUSH AX
	MOV AX,4
	PUSH AX
	PUSH 2

	POP BX
	POP BX

	MOV AX, 0
	PUSH AX

	POP BX
	POP AX
	CMP AX, BX
	JE L2
	MOV AX, 0
	JMP L3
L2:
	MOV AX, 1
L3:
	PUSH AX

	POP AX
	CMP AX, 0
	JE L4

	MOV AX, 0
	PUSH AX

	POP AX
	MOV DX,AX
	ADD SP, 2
	POP BP
	RET 2

L4:
	MOV AX, [BP-2]
	PUSH AX
	MOV AX,2
	PUSH AX
	PUSH 1

	MOV AX, [BP+4]
	PUSH AX
	MOV AX,4
	PUSH AX
	PUSH 2

	POP BX
	POP BX

	POP CX
	POP AX
	CMP AX, 0
	JE L5
	CMP AX, 2
	JE L7
	POP BX
	MOV SI, BX
	NEG SI
	MOV [BP+SI], CX
	POP BX
	PUSH CX
	JMP L6
L7:
	POP BX
	MOV SI, BX
	MOV [BP+SI], CX
	POP BX
	PUSH CX
	JMP L6
L5:
	POP BX
	MOV [BX], CX
	POP BX
	PUSH CX
L6:

	POP AX
	PUSH AX

	POP AX
L8:
	MOV AX, [BP+4]
	PUSH AX
	MOV AX,4
	PUSH AX
	PUSH 2

	POP BX
	POP BX

	MOV AX, 1
	PUSH AX

	POP BX
	POP AX
	SUB AX, BX
	PUSH AX

	CALL func
	PUSH DX

	MOV AX, [BP-2]
	PUSH AX
	MOV AX,2
	PUSH AX
	PUSH 1

	POP BX
	POP BX

	POP BX
	POP AX
	ADD AX, BX
	PUSH AX

	POP AX
	MOV DX,AX
	ADD SP, 2
	POP BP
	RET 2

	POP BP
	RET 2
	func ENDP

	func2 PROC
	PUSH BP
	MOV BP, SP

	SUB SP, 2
L9:
	MOV AX, [BP+4]
	PUSH AX
	MOV AX,4
	PUSH AX
	PUSH 2

	POP BX
	POP BX

	MOV AX, 0
	PUSH AX

	POP BX
	POP AX
	CMP AX, BX
	JE L10
	MOV AX, 0
	JMP L11
L10:
	MOV AX, 1
L11:
	PUSH AX

	POP AX
	CMP AX, 0
	JE L12

	MOV AX, 0
	PUSH AX

	POP AX
	MOV DX,AX
	ADD SP, 2
	POP BP
	RET 2

L12:
	MOV AX, [BP-2]
	PUSH AX
	MOV AX,2
	PUSH AX
	PUSH 1

	MOV AX, [BP+4]
	PUSH AX
	MOV AX,4
	PUSH AX
	PUSH 2

	POP BX
	POP BX

	POP CX
	POP AX
	CMP AX, 0
	JE L13
	CMP AX, 2
	JE L15
	POP BX
	MOV SI, BX
	NEG SI
	MOV [BP+SI], CX
	POP BX
	PUSH CX
	JMP L14
L15:
	POP BX
	MOV SI, BX
	MOV [BP+SI], CX
	POP BX
	PUSH CX
	JMP L14
L13:
	POP BX
	MOV [BX], CX
	POP BX
	PUSH CX
L14:

	POP AX
	PUSH AX

	POP AX
L16:
	MOV AX, [BP+4]
	PUSH AX
	MOV AX,4
	PUSH AX
	PUSH 2

	POP BX
	POP BX

	MOV AX, 1
	PUSH AX

	POP BX
	POP AX
	SUB AX, BX
	PUSH AX

	CALL func
	PUSH DX

	MOV AX, [BP-2]
	PUSH AX
	MOV AX,2
	PUSH AX
	PUSH 1

	POP BX
	POP BX

	POP BX
	POP AX
	ADD AX, BX
	PUSH AX

	POP AX
	MOV DX,AX
	ADD SP, 2
	POP BP
	RET 2

	POP BP
	RET 2
	func2 ENDP

	main PROC
	MOV AX, @DATA
	MOV DS, AX
	PUSH BP
	MOV BP, SP

	SUB SP, 2
L17:
	MOV AX, [BP-2]
	PUSH AX
	MOV AX,2
	PUSH AX
	PUSH 1

	MOV AX, 7
	PUSH AX

	CALL func
	PUSH DX

	POP CX
	POP AX
	CMP AX, 0
	JE L18
	CMP AX, 2
	JE L20
	POP BX
	MOV SI, BX
	NEG SI
	MOV [BP+SI], CX
	POP BX
	PUSH CX
	JMP L19
L20:
	POP BX
	MOV SI, BX
	MOV [BP+SI], CX
	POP BX
	PUSH CX
	JMP L19
L18:
	POP BX
	MOV [BX], CX
	POP BX
	PUSH CX
L19:

	POP AX
	PUSH AX

	POP AX
L21:
	PUSH AX
	MOV AX, [BP-2]
	CALL print_output
	CALL new_line
	POP AX
L22:
	MOV AX, 0
	PUSH AX

	POP AX
	MOV DX,AX
	ADD SP, 2
	POP BP
	MOV AX, 4CH
	INT 21H
	RET 0

	POP BP
	MOV AX, 4CH
	INT 21H
	RET 0
	main ENDP

new_line proc
    push ax
    push dx
    mov ah,2
    mov dl,0Dh
    int 21h
    mov ah,2
    mov dl,0Ah
    int 21h
    pop dx
    pop ax
    ret
new_line endp

print_output proc  ;print what is in ax
    push ax
    push bx
    push cx
    push dx
    push si
    lea si,number
    mov bx,10
    add si,4
    cmp ax,0
    jnge negate
print:
    xor dx,dx
    div bx
    mov [si],dl
    add [si],'0'
    dec si
    cmp ax,0
    jne print
    inc si
    lea dx,si
    mov ah,9
    int 21h
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
negate:
    push ax
    mov ah,2
    mov dl,'-'
    int 21h
    pop ax
    neg ax
    jmp print
print_output endp
END main

