; Author: Basel Al-Dwairi
; Program Name: Micro Project - Boolean Calculator
; Program Description: Calculates simple boolean operations
; Date: 2025-8-20

.386
.model flat, stdcall
.stack 4096


INCLUDE Irvine32.inc

.data

CalcTable byte 1				;Table for operations
	dword xANDy					;PROC name
	EntrySize = ($ - CalcTable)	;Size of eahc entry
	byte 2
	dword xORy
	byte 3
	dword NOTx
	byte 4
	dword xXORy 
	byte 5
	dword ExitProgram

	NumberOfEntries = ($ - CalcTable) / EntrySize ; for loops

	OpNameTable dword OpAND,OpOR,OpNOT,OpXOR, OpExit ;Array of OP names


	msg1 byte "Boolean Calculator",0ah,0dh,0ah,0dh ,0	;Strings
	msg2 byte "1.x AND y",0ah,0dh,0
	msg3 byte "2.x OR y",0ah,0dh,0
	msg4 byte "3.NOT x",0ah,0dh,0
	msg5 byte "4.x XOR y",0ah,0dh,0
	msg6 byte "5.Exit program",0ah,0dh,0
	msg7 byte "Preforming: ",0
	msg8 byte "Enter your choice: ",0
	msg9 byte "Enter X: ",0
	msg10 byte "Enter Y: ",0
	msg11 byte "Enter a valid number!",0
	msg12 byte "Dec: ",0
	msg13 byte "Bin: ",0
	msg14 byte "Exiting...", 0ah,0dh,0

	Op dword ?			;OP number
	X dword ?
	Y dword ?
	Result dword ?


.code
main PROC

start:
	call printMenu
	call ReadInt		;Read which OP to perform
	mov Op, eax
	cmp Op, 5
	ja error
	cmp Op, 0
	je error			;If OP is 0 or > 5, print error
	call OpName			;prints name of the OP


	mov ebx, offset CalcTable	;Loop throught the table
	mov ecx, NumberOfEntries	;to find the right OP

	l1:
		cmp al,[ebx]
		jne l2
		call near ptr [ebx + 1]
		jmp l3
	l2:
		add ebx, EntrySize
		loop l1

	error:		;If no match found, print error message the restart
		mov edx, offset msg11
		call CRLF
		call WriteString
		call CRLF
		call CRLF
	l3:			;OP finished, now wait and restart

	call WaitMsg
	jmp start

 exit
main ENDP

printMenu PROC			;Prints the menu
	call Clrscr
	mov edx, offset msg1
	call WriteString
	mov edx, offset msg2
	call WriteString
	mov edx, offset msg3
	call WriteString
	mov edx, offset msg4
	call WriteString
	mov edx, offset msg5
	call WriteString
	mov edx, offset msg6
	call WriteString
	ret


printMenu ENDP

OpName PROC uses eax	;Finds the name of the OP and Prints it
	call clrscr
	mov eax, Op
	;mov edx, offset OpNameTable
	dec eax
	;shl eax, 2
	mov ebx, OpNameTable[eax*4]
	call ebx
	ret
OpName ENDP

OpAND PROC

	mov edx, offset msg7
	call WriteString
	mov edx, offset msg2 + 2 ; +2 to skip the number and the dot
	call WriteString

	ret
OpAND ENDP

OpOR PROC

	mov edx, offset msg7
	call WriteString
	mov edx, offset msg3 + 2
	call WriteString
	ret
OpOR ENDP

OpNOT PROC
	mov edx, offset msg7
	call WriteString
	mov edx, offset msg4 + 2
	call WriteString
	ret
OpNOT ENDP

OpXOR PROC
	mov edx, offset msg7
	call WriteString
	mov edx, offset msg5 + 2
	call WriteString
	ret
OpXOR ENDP

OpExit PROC
	mov edx, offset msg14
	call WriteString
	ret
OpExit ENDP

TakeInput PROC uses eax		;ebx is used as mode(1 = two inputs)
	
	mov edx, offset msg9
	call WriteString
	call ReadInt
	mov X, eax
	test ebx, 1
	jz no			;No need for Y if NOT OP
	mov edx, offset msg10
	call WriteString
	call ReadInt
	mov Y, eax
	no:			
	ret
TakeInput ENDP

PrintResult PROC	;Prints the result in DEC and BIN


	mov eax, Result
	call CRLF
	mov edx, offset msg12
	call WriteString
	call WriteDec
	call CRLF
	mov edx, offset msg13
	call WriteString
	call WriteBin
	call CRLF
	call CRLF
	ret

PrintResult ENDP

xANDy PROC				;Called by the table

	mov ebx, 1			;Set the need for Y
	call TakeInput		; Get X and Y
	mov eax, X
	mov ebx, Y
	and eax, ebx		; Perform AND OP
	mov Result, eax		;Save result
	call PrintResult	;print the result

	ret
xANDy ENDP


xORy PROC
	
	mov ebx, 1
	call TakeInput
	mov eax, X
	mov ebx, Y
	or eax, ebx
	mov Result, eax
	call PrintResult
	ret

xORy ENDP


NOTx PROC


	mov ebx, 0
	call TakeInput
	mov eax, X
	not eax
	mov Result, eax
	call PrintResult
	ret
NOTx ENDP


xXORy PROC

	mov ebx, 1
	call TakeInput
	mov eax, X
	mov ebx, Y
	xor eax, ebx
	mov Result, eax
	call PrintResult
	ret
xXORy ENDP

ExitProgram PROC	;Exit the program
	
	invoke ExitProcess, 0
	ret
	
ExitProgram ENDP


END main