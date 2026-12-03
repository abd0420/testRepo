; ============================================================
; COAL - IRVINE CHAPTER 8 CHEAT SHEET (Up to 8.4 - PROTO)
; 8.1 Stack Frames | 8.2 Recursion | 8.3 INVOKE, ADDR, PROTO
; ============================================================
INCLUDE Irvine32.inc

; ---------- 8.3 PROTO - Declare procedures BEFORE main ----------
; PROTO tells assembler: "This procedure exists, these are its params"
; Syntax: ProcName PROTO, param1:type, param2:type
; This MUST be before you use INVOKE

AddTwo   PROTO, val1:DWORD, val2:DWORD
Swap     PROTO, pVal1:PTR DWORD, pVal2:PTR DWORD
ShowArray PROTO, pArray:PTR DWORD, arrCount:DWORD
CalcSum  PROTO, pArray:PTR DWORD, arrCount:DWORD
Factorial PROTO, n:DWORD

.data
valA DWORD 10
valB DWORD 20
myArray DWORD 10,20,30,40,50
msgAdd  BYTE "AddTwo (INVOKE): ",0
msgSwap BYTE "Before Swap: A=10 B=20, After Swap: ",0
msgSum  BYTE "Sum via Stack Frame Proc: ",0
msgFact BYTE "Factorial(5) via Recursion: ",0
msgLocal BYTE "Local Variables Demo: ",0

.code
main PROC
; ============================================================
; 8.3 INVOKE - The Modern Way to CALL
; INVOKE does PUSH + CALL for you, in REVERSE order
; ============================================================

    ; --- Old Way (Chapter 5) ---
    ; push valB
    ; push valA
    ; call AddTwo_Old

    ; --- New Way (Chapter 8) ---
    INVOKE AddTwo, valA, valB   ; Equivalent to push valB, push valA, call AddTwo
    ; EAX now has result
    mov edx, OFFSET msgAdd
    call WriteString
    call WriteDec
    call Crlf

; ============================================================
; 8.3 ADDR - Pass ADDRESS of variable
; ADDR is used with INVOKE to pass POINTER (By Reference)
; ============================================================
    mov edx, OFFSET msgSwap
    call WriteString
    call Crlf

    INVOKE Swap, ADDR valA, ADDR valB ; Pass pointers, not values
    mov eax, valA
    call WriteDec
    mov al, ' '
    call WriteChar
    mov eax, valB
    call WriteDec
    call Crlf

; ============================================================
; 8.3 INVOKE with Array Pointer
; ============================================================
    INVOKE ShowArray, ADDR myArray, LENGTHOF myArray
    call Crlf

    INVOKE CalcSum, ADDR myArray, LENGTHOF myArray
    mov edx, OFFSET msgSum
    call WriteString
    call WriteDec       ; EAX = sum
    call Crlf

; ============================================================
; 8.2 RECURSION - Procedure calls itself
; ============================================================
    mov edx, OFFSET msgFact
    call WriteString
    INVOKE Factorial, 5 ; 5! = 120
    call WriteDec
    call Crlf

    exit
main ENDP

; ============================================================
; 8.1 STACK FRAME - The Full Manual Version
; This is what Irvine wants you to UNDERSTAND
;
; Stack after CALL:
; [EBP+8]  = val1 (first param)
; [EBP+4]  = Return Address (pushed by CALL)
; [EBP]    = Old EBP (pushed by PUSH EBP)
; [EBP-4]  = Local Variable 1
; [EBP-8]  = Local Variable 2
;
; Steps:
; 1. push ebp      ; Save old base pointer
; 2. mov ebp, esp  ; EBP = top of stack = base of frame
; 3. sub esp, 8    ; Make room for 2 locals
; 4. ... use [ebp+8], [ebp-4] ...
; 5. mov esp, ebp  ; OR LEAVE - remove locals
; 6. pop ebp
; 7. ret 8         ; Return AND clean 2 params (8 bytes)
; ============================================================
AddTwo_Old PROC
    push ebp
    mov ebp, esp
    mov eax, [ebp+8]  ; val1
    add eax, [ebp+12] ; val2 (second param is +12, not +8!)
    pop ebp
    ret 8             ; Clean 8 bytes of params from stack
AddTwo_Old ENDP

; ============================================================
; 8.1 + 8.3 COMBINED - PROC with Parameters (Irvine Style)
; When you write PROC with params, MASM creates stack frame FOR YOU
; You can just use param names like val1, val2
; ============================================================
AddTwo PROC, val1:DWORD, val2:DWORD
    mov eax, val1
    add eax, val2
    ret               ; MASM auto adds ret 8 because 2 DWORD params
AddTwo ENDP

; ============================================================
; 8.1 LOCAL VARIABLES - Two Ways
; Way 1: LOCAL directive (MASM does sub esp for you)
; Way 2: ENTER / LEAVE (Older, manual)
; ============================================================
DemoLocals PROC
    LOCAL temp1:DWORD, temp2:DWORD ; MASM: sub esp, 8
    ; USE:
    mov temp1, 100
    mov temp2, 200
    mov eax, temp1
    add eax, temp2
    ret
DemoLocals ENDP

DemoEnterLeave PROC
    push ebp
    mov ebp, esp
    sub esp, 8        ; 2 local DWORDs
    ; OR: enter 8, 0  ; Does push ebp, mov ebp,esp, sub esp,8 in one instruction

    mov DWORD PTR [ebp-4], 100 ; Local 1
    mov DWORD PTR [ebp-8], 200 ; Local 2
    mov eax, [ebp-4]
    add eax, [ebp-8]

    ; Cleanup:
    mov esp, ebp
    pop ebp
    ; OR: leave       ; Does mov esp,ebp + pop ebp in one instruction
    ret
DemoEnterLeave ENDP

; ============================================================
; 8.1 PASS BY REFERENCE - Using Pointers
; Swap needs to CHANGE original variables, so we pass ADDRESSES
; Inside, we use [pVal1] to get the ADDRESS, then [eax] to get VALUE
; ============================================================
Swap PROC, pVal1:PTR DWORD, pVal2:PTR DWORD
    push eax
    push ebx

    mov eax, pVal1    ; eax = address of valA
    mov ebx, pVal2    ; ebx = address of valB

    ; Swap values at those addresses
    mov ecx, [eax]    ; ecx = *pVal1 (value of A)
    push ecx          ; Save A

    mov ecx, [ebx]    ; ecx = *pVal2 (value of B)
    mov [eax], ecx    ; *pVal1 = B

    pop ecx
    mov [ebx], ecx    ; *pVal2 = A

    pop ebx
    pop eax
    ret
Swap ENDP

; ============================================================
; 8.1 PASS ARRAY + USES (Save Registers)
; USES tells MASM to push/pop registers for you
; Very important in exams to not destroy caller's registers
; ============================================================
ShowArray PROC USES esi ecx, pArray:PTR DWORD, arrCount:DWORD
    mov esi, pArray
    mov ecx, arrCount
DisplayLoop:
    mov eax, [esi]
    call WriteDec
    mov al, ' '
    call WriteChar
    add esi, 4        ; Next DWORD
    loop DisplayLoop
    ret
ShowArray ENDP

CalcSum PROC USES esi ecx, pArray:PTR DWORD, arrCount:DWORD
    mov esi, pArray
    mov ecx, arrCount
    mov eax, 0        ; sum = 0
SumLoop:
    add eax, [esi]
    add esi, 4
    loop SumLoop
    ret               ; Return sum in EAX
CalcSum ENDP

; ============================================================
; 8.2 RECURSION - Factorial
; Factorial(n) = n * Factorial(n-1)
; Base Case: if n <= 1, return 1
; MUST have base case, else infinite recursion -> Stack Overflow
;
; Stack Trace for Factorial(3):
; Factorial(3) -> 3 * Factorial(2)
;   Factorial(2) -> 2 * Factorial(1)
;     Factorial(1) -> returns 1
;   returns 2*1=2
; returns 3*2=6
; ============================================================
Factorial PROC, n:DWORD
    cmp n, 1
    ja RecursiveCase  ; If n > 1, recurse
    mov eax, 1        ; Base Case: return 1
    jmp DoneFact

RecursiveCase:
    ; Calculate Factorial(n-1)
    mov eax, n
    dec eax
    INVOKE Factorial, eax ; Recursive CALL, result in EAX
    ; Now EAX = Factorial(n-1)
    ; Multiply by n
    mov ecx, n
    mul ecx             ; EDX:EAX = EAX * ECX
    ; EAX = n * Factorial(n-1)

DoneFact:
    ret
Factorial ENDP

; ============================================================
; 8.2 RECURSION - Fibonacci (Extra, Examiners Love This)
; Fib(0)=0, Fib(1)=1, Fib(n)=Fib(n-1)+Fib(n-2)
; ============================================================
Fibonacci PROC, n:DWORD
    cmp n, 1
    jbe BaseFib       ; If n <= 1, return n
    ; Fib(n-1)
    mov eax, n
    dec eax
    INVOKE Fibonacci, eax
    push eax          ; Save Fib(n-1) on stack

    ; Fib(n-2)
    mov eax, n
    sub eax, 2
    INVOKE Fibonacci, eax
    pop ecx           ; ecx = Fib(n-1)
    add eax, ecx      ; eax = Fib(n-2) + Fib(n-1)
    jmp DoneFib
BaseFib:
    mov eax, n
DoneFib:
    ret
Fibonacci ENDP

END main