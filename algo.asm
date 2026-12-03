; ============================================================================
; SHEET 4: SEARCHING & SORTING ALGORITHMS (DWORD Arrays, Ascending)
; Linear Search | Binary Search | Bubble | Selection | Insertion | Merge
; ============================================================================
INCLUDE Irvine32.inc

LinearSearch  PROTO, pArr:PTR DWORD, count:DWORD, target:DWORD
BinarySearch  PROTO, pArr:PTR DWORD, count:DWORD, target:DWORD
BubbleSort    PROTO, pArr:PTR DWORD, count:DWORD
SelectionSort PROTO, pArr:PTR DWORD, count:DWORD
InsertionSort PROTO, pArr:PTR DWORD, count:DWORD
MergeSort     PROTO, pArr:PTR DWORD, left:DWORD, right:DWORD, pTemp:PTR DWORD
Merge         PROTO, pArr:PTR DWORD, left:DWORD, mid:DWORD, right:DWORD, pTemp:PTR DWORD

.data
arr1    DWORD 5, 2, 9, 1, 7, 3
arr2    DWORD 5, 2, 9, 1, 7, 3
arr3    DWORD 5, 2, 9, 1, 7, 3
arr4    DWORD 5, 2, 9, 1, 7, 3
tempArr DWORD 6 DUP(0)
LEN = 6

.code
main PROC
    INVOKE BubbleSort,    ADDR arr1, LEN
    INVOKE SelectionSort, ADDR arr2, LEN
    INVOKE InsertionSort, ADDR arr3, LEN
    INVOKE MergeSort,     ADDR arr4, 0, LEN-1, ADDR tempArr

    ; Search sorted arr1 (1, 2, 3, 5, 7, 9) for 7 -> EAX = index (4) or -1
    INVOKE LinearSearch,  ADDR arr1, LEN, 7
    INVOKE BinarySearch,  ADDR arr1, LEN, 7
    exit
main ENDP

; ----------------------------------------------------------------------------
; 1. LINEAR SEARCH — O(n), works on unsorted arrays. Returns index or -1 in EAX
; ----------------------------------------------------------------------------
LinearSearch PROC USES esi ecx, pArr:PTR DWORD, count:DWORD, target:DWORD
    mov esi, pArr
    mov ecx, 0
LinLoop:
    cmp ecx, count
    jae LinNotFound
    mov eax, [esi + ecx*4]
    cmp eax, target
    je  LinFound
    inc ecx
    jmp LinLoop
LinFound:
    mov eax, ecx
    ret
LinNotFound:
    mov eax, -1
    ret
LinearSearch ENDP

; ----------------------------------------------------------------------------
; 2. BINARY SEARCH — O(log n), requires SORTED array. Returns index or -1 in EAX
; ----------------------------------------------------------------------------
BinarySearch PROC USES esi ebx ecx edx, pArr:PTR DWORD, count:DWORD, target:DWORD
    mov esi, pArr
    mov ebx, 0                  ; low = 0
    mov ecx, count
    dec ecx                     ; high = count - 1
BinLoop:
    cmp ebx, ecx
    jg  BinNotFound             ; Signed JG because high can become -1
    mov eax, ebx
    add eax, ecx
    shr eax, 1                  ; mid = (low + high) / 2
    mov edx, [esi + eax*4]      ; arr[mid]
    cmp edx, target
    je  BinFound
    jl  GoRight                 ; arr[mid] < target -> low = mid + 1
    dec eax
    mov ecx, eax                ; arr[mid] > target -> high = mid - 1
    jmp BinLoop
GoRight:
    inc eax
    mov ebx, eax
    jmp BinLoop
BinFound:
    ret                         ; EAX already holds mid
BinNotFound:
    mov eax, -1
    ret
BinarySearch ENDP

; ----------------------------------------------------------------------------
; 3. BUBBLE SORT — Swap adjacent out-of-order pairs; largest bubbles to end
; ----------------------------------------------------------------------------
BubbleSort PROC USES eax ebx ecx edx esi edi, pArr:PTR DWORD, count:DWORD
    mov ecx, count
    dec ecx                     ; Outer passes = n - 1
    mov esi, 0                  ; i = 0
OuterBubble:
    push ecx
    mov ecx, count
    sub ecx, esi
    dec ecx                     ; Inner comparisons = n - 1 - i
    mov edi, 0                  ; j = 0
    mov eax, pArr
InnerBubble:
    mov ebx, [eax + edi*4]      ; arr[j]
    mov edx, [eax + edi*4 + 4]  ; arr[j+1]
    cmp ebx, edx
    jbe NoSwapBubble            ; Use JLE for signed SDWORDs
    mov [eax + edi*4], edx
    mov [eax + edi*4 + 4], ebx
NoSwapBubble:
    inc edi
    loop InnerBubble
    pop ecx
    inc esi
    loop OuterBubble
    ret
BubbleSort ENDP

; ----------------------------------------------------------------------------
; 4. SELECTION SORT — Find min in [i..n-1], swap into position i
; ----------------------------------------------------------------------------
SelectionSort PROC USES eax ebx ecx edx esi edi, pArr:PTR DWORD, count:DWORD
    mov eax, pArr
    mov esi, 0                  ; i = 0
OuterSel:
    mov ebx, count
    dec ebx
    cmp esi, ebx
    jae DoneSel                 ; i >= n - 1
    mov edi, esi                ; minIdx = i
    mov ecx, esi
    inc ecx                     ; j = i + 1
InnerSel:
    cmp ecx, count
    jae SwapSel
    mov ebx, [eax + ecx*4]      ; arr[j]
    mov edx, [eax + edi*4]      ; arr[minIdx]
    cmp ebx, edx
    jae NotMin
    mov edi, ecx                ; minIdx = j
NotMin:
    inc ecx
    jmp InnerSel
SwapSel:
    cmp edi, esi
    je  NoSwapSel
    mov ebx, [eax + esi*4]
    mov edx, [eax + edi*4]
    mov [eax + esi*4], edx
    mov [eax + edi*4], ebx
NoSwapSel:
    inc esi
    jmp OuterSel
DoneSel:
    ret
SelectionSort ENDP

; ----------------------------------------------------------------------------
; 5. INSERTION SORT — Shift elements > key right, insert key into sorted prefix
; ----------------------------------------------------------------------------
InsertionSort PROC USES eax ebx edx esi edi, pArr:PTR DWORD, count:DWORD
    mov eax, pArr
    mov esi, 1                  ; i = 1
OuterIns:
    cmp esi, count
    jae DoneIns
    mov ebx, [eax + esi*4]      ; key = arr[i]
    mov edi, esi
    dec edi                     ; j = i - 1
InnerIns:
    cmp edi, 0
    jl  InsertKey               ; Must be signed JL (j < 0)
    mov edx, [eax + edi*4]      ; arr[j]
    cmp edx, ebx
    jbe InsertKey               ; Stop when arr[j] <= key
    mov [eax + edi*4 + 4], edx  ; arr[j+1] = arr[j]
    dec edi
    jmp InnerIns
InsertKey:
    mov [eax + edi*4 + 4], ebx  ; arr[j+1] = key
    inc esi
    jmp OuterIns
DoneIns:
    ret
InsertionSort ENDP

; ----------------------------------------------------------------------------
; 6. MERGE SORT & MERGE — Recursive Divide & Conquer
; ----------------------------------------------------------------------------
MergeSort PROC USES eax, pArr:PTR DWORD, left:DWORD, right:DWORD, pTemp:PTR DWORD
    mov eax, left
    cmp eax, right
    jae DoneMS                  ; Base case: 1 element
    add eax, right
    shr eax, 1                  ; mid = (left + right) / 2
    INVOKE MergeSort, pArr, left, eax, pTemp
    inc eax
    INVOKE MergeSort, pArr, eax, right, pTemp
    dec eax
    INVOKE Merge, pArr, left, eax, right, pTemp
DoneMS:
    ret
MergeSort ENDP

Merge PROC USES eax ebx ecx edx esi edi, pArr:PTR DWORD, left:DWORD, mid:DWORD, right:DWORD, pTemp:PTR DWORD
    mov esi, left               ; i = left
    mov edi, mid
    inc edi                     ; j = mid + 1
    mov ecx, left               ; k = left
MergeLoop:
    cmp esi, mid
    ja  CopyRight
    cmp edi, right
    ja  CopyLeft
    mov eax, pArr
    mov ebx, [eax + esi*4]
    mov edx, [eax + edi*4]
    cmp ebx, edx
    ja  TakeRight
    mov eax, pTemp
    mov [eax + ecx*4], ebx
    inc esi
    inc ecx
    jmp MergeLoop
TakeRight:
    mov eax, pTemp
    mov [eax + ecx*4], edx
    inc edi
    inc ecx
    jmp MergeLoop
CopyLeft:
    cmp esi, mid
    ja  CopyBack
    mov eax, pArr
    mov ebx, [eax + esi*4]
    mov eax, pTemp
    mov [eax + ecx*4], ebx
    inc esi
    inc ecx
    jmp CopyLeft
CopyRight:
    cmp edi, right
    ja  CopyBack
    mov eax, pArr
    mov ebx, [eax + edi*4]
    mov eax, pTemp
    mov [eax + ecx*4], ebx
    inc edi
    inc ecx
    jmp CopyRight
CopyBack:
    mov ecx, left
CopyBackLoop:
    cmp ecx, right
    ja  DoneMerge
    mov eax, pTemp
    mov ebx, [eax + ecx*4]
    mov eax, pArr
    mov [eax + ecx*4], ebx
    inc ecx
    jmp CopyBackLoop
DoneMerge:
    ret
Merge ENDP

END main