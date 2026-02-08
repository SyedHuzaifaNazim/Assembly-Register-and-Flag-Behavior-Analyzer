; =============================================================
; COAL FINAL PROJECT: Register & Flag Analyzer (32-bit Irvine)
; =============================================================

INCLUDE Irvine32.inc

.data
    ; --- UI Strings ---
    header      BYTE "=== Register & Flag Analyzer (Irvine32) ===", 0dh, 0ah, 0
    menu        BYTE 0dh, 0ah, "Select Operation:", 0dh, 0ah
                BYTE "1. ADD", 0dh, 0ah
                BYTE "2. SUB", 0dh, 0ah
                BYTE "3. AND", 0dh, 0ah
                BYTE "4. OR", 0dh, 0ah
                BYTE "5. Exit", 0dh, 0ah
                BYTE "Enter Choice: ", 0
    
    msg_op1     BYTE "Enter 1st Hex Digit (e.g. A, 5): ", 0
    msg_op2     BYTE "Enter 2nd Hex Digit (e.g. 2, B): ", 0
    msg_res     BYTE "Result (Hex): ", 0
    msg_bin     BYTE "   Binary: ", 0
    
    ; --- Flag Status Strings ---
    str_cf      BYTE "Carry Flag (CF):    ", 0
    str_zf      BYTE "Zero Flag (ZF):     ", 0
    str_sf      BYTE "Sign Flag (SF):     ", 0
    str_of      BYTE "Overflow Flag (OF): ", 0
    str_pf      BYTE "Parity Flag (PF):   ", 0
    
    set_msg     BYTE "SET (1)", 0dh, 0ah, 0
    clr_msg     BYTE "CLEAR (0)", 0dh, 0ah, 0
    
    border      BYTE "----------------------------------", 0dh, 0ah, 0

    ; --- Variables ---
    val1        DWORD ?
    val2        DWORD ?
    result      DWORD ?
    saveFlags   DWORD ?

.code
main PROC
    ; Set text color for better UI
    mov  eax, white + (black * 16)
    call SetTextColor
    call Clrscr

START:
    mov  edx, OFFSET header
    call WriteString

    ; Print Menu
    mov  edx, OFFSET menu
    call WriteString
    call ReadInt        ; Input is in EAX
    
    cmp  eax, 5
    je   EXIT_PROG
    mov  ebx, eax       ; Store choice in EBX

    ; --- Input Phase ---
    ; Get First Number (Hex)
    mov  edx, OFFSET msg_op1
    call WriteString
    call ReadHex        ; Irvine lib reads Hex into EAX
    mov  val1, eax

    ; Get Second Number (Hex)
    mov  edx, OFFSET msg_op2
    call WriteString
    call ReadHex
    mov  val2, eax

    call Crlf           ; Print new line

    ; --- Execution Phase ---
    mov  eax, val1      ; Load val1
    
    cmp  ebx, 1
    je   DO_ADD
    cmp  ebx, 2
    je   DO_SUB
    cmp  ebx, 3
    je   DO_AND
    cmp  ebx, 4
    je   DO_OR
    jmp  START

DO_ADD:
    add  eax, val2
    jmp  ANALYZE
DO_SUB:
    sub  eax, val2
    jmp  ANALYZE
DO_AND:
    and  eax, val2
    jmp  ANALYZE
DO_OR:
    or   eax, val2
    jmp  ANALYZE

ANALYZE:
    ; =================================================
    ; CAPTURE FLAGS (32-bit Style)
    ; =================================================
    pushfd              ; Push EFLAGS (32-bit flags) to stack
    pop  saveFlags      ; Pop into variable to analyze safely
    mov  result, eax    ; Save math result

    ; --- Display Result ---
    mov  edx, OFFSET msg_res
    call WriteString
    mov  eax, result
    call WriteHex       ; Irvine lib prints EAX in Hex
    
    mov  edx, OFFSET msg_bin
    call WriteString
    mov  eax, result
    call WriteBin       ; Irvine lib prints EAX in Binary
    call Crlf
    call Crlf

    ; --- Analyze Flags ---
    ; 1. Carry Flag (Bit 0)
    mov  edx, OFFSET str_cf
    call WriteString
    mov  eax, saveFlags
    test eax, 1         ; Check Bit 0
    call PRINT_STATUS

    ; 2. Parity Flag (Bit 2)
    mov  edx, OFFSET str_pf
    call WriteString
    mov  eax, saveFlags
    test eax, 4         ; Check Bit 2
    call PRINT_STATUS

    ; 3. Zero Flag (Bit 6)
    mov  edx, OFFSET str_zf
    call WriteString
    mov  eax, saveFlags
    test eax, 40h       ; Check Bit 6
    call PRINT_STATUS

    ; 4. Sign Flag (Bit 7)
    mov  edx, OFFSET str_sf
    call WriteString
    mov  eax, saveFlags
    test eax, 80h       ; Check Bit 7
    call PRINT_STATUS

    ; 5. Overflow Flag (Bit 11)
    mov  edx, OFFSET str_of
    call WriteString
    mov  eax, saveFlags
    test eax, 800h      ; Check Bit 11 (Hex 800)
    call PRINT_STATUS

    mov  edx, OFFSET border
    call WriteString
    call WaitMsg        ; "Press any key to continue..."
    call Clrscr
    jmp  START

EXIT_PROG:
    exit
main ENDP

; --- Subroutine to print SET or CLEAR ---
PRINT_STATUS PROC
    jz   IS_CLEAR       ; Zero flag set means TEST result was 0
    mov  edx, OFFSET set_msg
    call WriteString
    ret
IS_CLEAR:
    mov  edx, OFFSET clr_msg
    call WriteString
    ret
PRINT_STATUS ENDP

END main