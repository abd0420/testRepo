INCLUDE Irvine32.inc
.data
val DWORD 0F0F0F0Fh
msg BYTE "Result: ",0
.code
main PROC
    mov eax, val

; ============================================================
; CH 6: BOOLEAN / BIT MANIPULATION
; ============================================================
    ; --- 1. AND = CLEAR bits (masking) ---
    ; AND with 0 = clears, AND with 1 = keeps
    mov eax, 0FFh
    and eax, 0F0h      ; Keep only upper 4 bits: 0F0h
                       ; Use: Clear lower bits, check if bit is 0

    ; --- 2. OR = SET bits ---
    ; OR with 1 = sets, OR with 0 = keeps
    mov eax, 0F0h
    or eax, 00Fh       ; Set lower 4 bits: 0FFh
                       ; Use: Set single bit: OR eax, 00000010b (set bit 1)

    ; --- 3. XOR = TOGGLE bits ---
    ; XOR with 1 = flips, XOR with 0 = keeps
    mov eax, 0FFh
    xor eax, 0FFh      ; Toggle all: 00h
    ; Use: Toggle single bit: XOR eax, 00000100b (flip bit 2)

    ; --- 4. NOT = INVERT all bits ---
    mov eax, 0F0Fh
    not eax            ; 0F0F0h -> F0F0h

    ; --- 5. TEST = Check bits WITHOUT changing value ---
    ; TEST does AND but doesn't store result, only sets flags
    mov eax, 00001000b ; Check bit 3
    test eax, 00001000b
    jz BitIsZero       ; ZF=1 means bit was 0
    ; ZF=0 means bit was 1
BitIsZero:

    ; --- 6. SINGLE BIT SET / CLEAR / TOGGLE ---
    mov eax, 0
    bts eax, 3         ; BTS = Bit Test & Set: Set bit 3 -> eax=8
    btr eax, 3         ; BTR = Bit Test & Reset: Clear bit 3 -> eax=0
    btc eax, 3         ; BTC = Bit Test & Complement: Toggle bit 3 -> eax=8
    bt eax, 3          ; BT = Bit Test only: Check bit 3, sets CF

    ; --- 7. MULTIPLE BITS AT ONCE (Masking) ---
    mov eax, 10101010b
    and eax, 11110000b ; Clear lower 4 bits at once
    or eax,  00001111b ; Set lower 4 bits at once
    xor eax, 11111111b ; Toggle all 8 bits at once

; ============================================================
; CH 7: SHIFTING & ROTATING
; ============================================================
    ; --- SHL = Logical Shift Left = * 2^n ---
    mov eax, 5
    shl eax, 2         ; 5 * 4 = 20, fills with 0s, CF = last bit shifted out

    ; --- SHR = Logical Shift Right = / 2^n (Unsigned) ---
    mov eax, 20
    shr eax, 2         ; 20 / 4 = 5, fills with 0s

    ; --- SAR = Arithmetic Shift Right = / 2^n (Signed, keeps sign) ---
    mov eax, -20
    sar eax, 2         ; -20 / 4 = -5, fills with 1s (preserves sign)
    ; Use SAR for negative numbers, SHR for positive

    ; --- SAL = Same as SHL ---
    mov eax, 5
    sal eax, 1         ; 10

    ; --- ROL / ROR = Rotate (bits wrap around, no loss) ---
    mov al, 10000001b
    rol al, 1          ; 00000011b - Left bit wraps to right, CF = old MSB
    ror al, 1          ; Back to 10000001b

    ; --- RCL / RCR = Rotate THROUGH Carry ---
    ; Uses CF as 9th bit. Used for multi-word shifts
    mov al, 10000001b
    stc                ; Set CF=1
    rcl al, 1          ; Rotate left through carry
    rcr al, 1          ; Rotate back

    ; --- SHLD / SHRD = Double Precision Shift (Ch 7 Advanced) ---
    ; SHLD dest, src, count - Shift dest left, fill from src
    mov eax, 0FFFF0000h
    mov ebx, 0AAAAAAAAh
    shld eax, ebx, 4   ; Shift EAX left 4, fill low bits from EBX

    exit
main ENDP
END main