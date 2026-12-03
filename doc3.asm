; ============================================================
; COAL FINAL CHEAT SHEET - Irvine32
; Covers: 2D Array, 1D Array, String Primitives, Irvine String Library
; ============================================================
INCLUDE Irvine32.inc

.data
; ---------- 1. FOR 2D ARRAY (Module 1) ----------
rows = 4
cols = 5
Inventory BYTE 10,20,30,40,50,
               15,25,35,45,55,
               12,22,32,42,52,
               18,28,38,48,58
ProductTotals BYTE 5 DUP(0)      ; To store column sums
RowTotals     BYTE 4 DUP(0)      ; To store row sums

msg2D     BYTE "--- 2D Array (Row Major) ---",0
msgRow    BYTE "Row Totals: ",0
msgCol    BYTE "Column Totals: ",0
msgSpace  BYTE " ",0
msgNewLine BYTE 0dh,0ah,0

; ---------- 2. FOR 1D ARRAY (Module 2, 3) ----------
arr1D     DWORD 10,20,30,40,50
arr1D_len = ($ - arr1D) / TYPE arr1D  ; Trick: auto-calculate length = 5
copyArr   DWORD 5 DUP(0)               ; Destination for MOVSD
msg1D     BYTE "--- 1D Array Copy using MOVSD ---",0
msgSum    BYTE "Sum of 1D Array: ",0
targetVal DWORD 30
msgFound  BYTE "Found at index: ",0
msgNotFound BYTE "Not Found",0

; ---------- 3. FOR STRINGS (Module 4, 5) ----------
strSource BYTE "Hello World",0
strDest   BYTE 20 DUP(0)
str1      BYTE "Assembly",0
str2      BYTE "assembly",0
str3      BYTE "  Hello  ",0  ; For Str_trim
msgStr    BYTE "--- String Primitives & Library ---",0
msgCopy   BYTE "Copied String: ",0
msgLen    BYTE "Length: ",0
msgCmp    BYTE "Compare Result (0=Equal): ",0
msgUpper  BYTE "Uppercase: ",0

.code
main PROC
; ============================================================
; PART A: TRAVERSING & DISPLAYING 2D ARRAY
; Formula: Offset = (Row * numCols + Col) * ElementSize
; For BYTE, ElementSize = 1, so Offset = Row*5 + Col
; ============================================================
    mov edx, OFFSET msg2D
    call WriteString
    call Crlf

    mov ecx, rows       ; Outer loop = rows
    mov esi, 0          ; esi = row = 0
Display2D_Outer:
    push ecx            ; SAVE outer loop counter! Inner loop uses ECX
    mov ecx, cols       ; Inner loop = cols
    mov edi, 0          ; edi = col = 0
Display2D_Inner:
    ; --- Calculate Offset ---
    mov eax, esi        ; eax = row
    mov ebx, cols
    imul eax, ebx       ; eax = row * 5
    add eax, edi        ; eax = row*5 + col
    movzx eax, Inventory[eax] ; Get BYTE value, zero-extend to EAX
    call WriteDec       ; Print number
    mov al, ' '         ; Print space
    call WriteChar

    inc edi             ; col++
    loop Display2D_Inner

    call Crlf           ; New line after each row
    pop ecx             ; RESTORE outer loop counter
    inc esi             ; row++
    loop Display2D_Outer

; ============================================================
; PART B: COLUMN SUMS (Module 1 - Product Totals)
; Outer = Col, Inner = Row. Because we go DOWN the column.
; ============================================================
    mov edx, OFFSET msgCol
    call WriteString

    mov ecx, cols       ; 5 products
    mov esi, 0          ; esi = col
ColOuter:
    mov eax, 0          ; sum = 0
    mov edx, 0          ; edx = row = 0
    push ecx            ; Save outer ECX
    mov ecx, rows       ; Inner = 4 warehouses
ColInner:
    mov ebx, edx        ; ebx = row
    imul ebx, cols      ; ebx = row * 5
    add ebx, esi        ; ebx = row*5 + col
    movzx ebx, Inventory[ebx]
    add eax, ebx        ; sum += Inventory[row][col]
    inc edx             ; row++
    loop ColInner

    mov ProductTotals[esi], al ; Store sum (fits in BYTE)
    movzx eax, ProductTotals[esi]
    call WriteDec
    mov al, ' '
    call WriteChar

    pop ecx
    inc esi             ; col++
    loop ColOuter
    call Crlf

; ============================================================
; PART C: ROW SUMS (Same idea, swapped)
; Outer = Row, Inner = Col. This is FASTER - sequential memory.
; ============================================================
    mov edx, OFFSET msgRow
    call WriteString

    mov ecx, rows
    mov esi, 0          ; row
RowOuter:
    mov eax, 0
    mov edx, 0          ; col
    push ecx
    mov ecx, cols
RowInner:
    mov ebx, esi
    imul ebx, cols
    add ebx, edx        ; offset = row*5 + col
    movzx ebx, Inventory[ebx]
    add eax, ebx
    inc edx
    loop RowInner

    mov RowTotals[esi], al
    movzx eax, RowTotals[esi]
    call WriteDec
    mov al, ' '
    call WriteChar

    pop ecx
    inc esi
    loop RowOuter
    call Crlf
    call Crlf

; ============================================================
; PART D: 1D ARRAY - SUM, COPY, SEARCH
; ============================================================
    mov edx, OFFSET msg1D
    call WriteString
    call Crlf

    ; --- D1: COPY using MOVSD (String Primitive for DWORDs) ---
    ; MOVSD copies DWORD from [ESI] to [EDI], auto increments both
    ; Must set: ESI = source, EDI = dest, ECX = count, CLD = forward
    cld                 ; Clear Direction Flag = Forward (ESI/EDI increase)
    mov esi, OFFSET arr1D
    mov edi, OFFSET copyArr
    mov ecx, arr1D_len  ; 5
    rep movsd           ; Repeat MOVSD ECX times

    ; Display copied array to prove it worked
    mov ecx, arr1D_len
    mov esi, OFFSET copyArr
DisplayCopy:
    mov eax, [esi]
    call WriteDec
    mov al, ' '
    call WriteChar
    add esi, 4          ; Next DWORD
    loop DisplayCopy
    call Crlf

    ; --- D2: SUM of 1D Array (Simple Loop) ---
    mov edx, OFFSET msgSum
    call WriteString
    mov ecx, arr1D_len
    mov esi, OFFSET arr1D
    mov eax, 0          ; sum
SumLoop:
    add eax, [esi]
    add esi, 4
    loop SumLoop
    call WriteDec
    call Crlf

    ; --- D3: SEARCH using SCASD (Scan DWORD) ---
    ; SCASD compares EAX with [EDI], sets flags like CMP
    ; If found, ZF=1. Need: EDI = array, ECX = count, EAX = value, CLD
    cld
    mov eax, targetVal  ; Search for 30
    mov edi, OFFSET arr1D
    mov ecx, arr1D_len
    repne scasd         ; Repeat while Not Equal (ZF=0)
    ; After loop, if ZF=1, found. EDI points AFTER found element.
    jnz NotFound1D
    mov edx, OFFSET msgFound
    call WriteString
    ; Index = (arr1D_len - ECX) - 1
    mov eax, arr1D_len
    sub eax, ecx
    dec eax
    call WriteDec
    jmp DoneSearch
NotFound1D:
    mov edx, OFFSET msgNotFound
    call WriteString
DoneSearch:
    call Crlf
    call Crlf

; ============================================================
; PART E: STRING PRIMITIVES (Module 4 & 5 - THE CORE)
; Rules: ALWAYS do CLD first, set ESI, EDI, ECX correctly
; ============================================================
    mov edx, OFFSET msgStr
    call WriteString
    call Crlf

    ; --- E1: MOVSB - Copy BYTE String ---
    ; Copies BYTE from [ESI] to [EDI]
    cld
    mov esi, OFFSET strSource
    mov edi, OFFSET strDest
    mov ecx, SIZEOF strSource ; Includes null terminator (12)
    rep movsb           ; Repeat MOVSB ECX times

    mov edx, OFFSET msgCopy
    call WriteString
    mov edx, OFFSET strDest
    call WriteString
    call Crlf

    ; --- E2: LODSB / STOSB - Load / Store BYTE ---
    ; LODSB: AL = [ESI], ESI++
    ; STOSB: [EDI] = AL, EDI++
    ; Example: Copy first char manually
    cld
    mov esi, OFFSET strSource
    mov edi, OFFSET strDest
    lodsb               ; AL = 'H'
    stosb               ; strDest[0] = 'H'

    ; --- E3: CMPSB - Compare Two Strings ---
    ; CMPSB: Compares [ESI] vs [EDI], sets flags, ESI++, EDI++
    ; Use REPE CMPSB to compare whole strings
    cld
    mov esi, OFFSET str1
    mov edi, OFFSET str2
    mov ecx, SIZEOF str1 ; Length to compare
    repe cmpsb          ; Repeat while Equal
    ; If ZF=1 after, strings are equal up to ECX
    ; NOTE: "Assembly" vs "assembly" are NOT equal (Case Sensitive - 'A'=65, 'a'=97)

    ; --- E4: SCASB - Scan String for a Char ---
    ; SCASB: Compares AL vs [EDI], sets flags, EDI++
    ; Example: Find 'W' in "Hello World"
    cld
    mov al, 'W'
    mov edi, OFFSET strSource
    mov ecx, SIZEOF strSource
    repne scasb         ; Repeat while Not Equal
    jnz CharNotFound
    ; Found! Position = SIZEOF - ECX - 1
CharNotFound:

; ============================================================
; PART F: IRVINE STRING LIBRARY FUNCTIONS
; These are procedures, NOT primitives. They use ESI/EDX.
; ============================================================
    ; --- F1: Str_length - Returns length in EAX ---
    mov edx, OFFSET msgLen
    call WriteString
    mov edx, OFFSET strSource
    call Str_length     ; EAX = length (11, not including null)
    call WriteDec
    call Crlf

    ; --- F2: Str_copy - Copy string ---
    ; Input: ESI = source, EDI = dest
    mov esi, OFFSET strSource
    mov edi, OFFSET strDest
    call Str_copy

    ; --- F3: Str_compare - Compare strings ---
    ; Input: ESI = str1, EDI = str2
    ; Output: ZF=1 if equal, Carry Flag tells greater/less
    mov edx, OFFSET msgCmp
    call WriteString
    mov esi, OFFSET str1
    mov edi, OFFSET str2
    call Str_compare    ; Compare "Assembly" vs "assembly"
    ; ZF=0 here because case differs
    mov eax, 0
    jz EqualStr
    mov eax, 1          ; Not equal
EqualStr:
    call WriteDec
    call Crlf

    ; --- F4: Str_ucase - Convert to UPPERCASE ---
    ; Input: EDX = string offset, modifies in place
    mov edx, OFFSET msgUpper
    call WriteString
    mov edx, OFFSET str2 ; "assembly"
    call Str_ucase      ; Becomes "ASSEMBLY"
    mov edx, OFFSET str2
    call WriteString
    call Crlf

    ; --- F5: Str_trim - Remove leading/trailing spaces ---
    ; Input: EDX = string, Output: EAX = 1 if trimmed
    mov edx, OFFSET str3 ; "  Hello  "
    call Str_trim
    mov edx, OFFSET str3
    call WriteString
    call Crlf

    ; --- F6: Str_lcase - Convert to lowercase ---
    ; mov edx, OFFSET str1
    ; call Str_lcase

    exit
main ENDP
END main