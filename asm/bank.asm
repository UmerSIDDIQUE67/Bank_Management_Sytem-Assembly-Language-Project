.MODEL SMALL
.STACK 100H

.DATA
    menu DB 10,13,"1. Create Account",10,13
         DB "2. Deposit",10,13
         DB "3. Withdraw",10,13
         DB "4. Check Balance",10,13
         DB "5. Exit",10,13
         DB "Enter Choice: $"

    msgCreate DB 10,13,"Account Created. Balance = 0$"
    msgDeposit DB 10,13,"Enter Amount: $"
    msgWithdraw DB 10,13,"Enter Amount: $"
    msgBalance DB 10,13,"Balance: $"
    msgInvalid DB 10,13,"Invalid Choice!$"
    msgNoFunds DB 10,13,"Insufficient Balance!$"

    balance DW 0
    amount  DW 0

.CODE

MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

START:

    LEA DX, menu
    MOV AH, 09H
    INT 21H

    MOV AH, 01H
    INT 21H
    SUB AL, '0'

    CMP AL, 1
    JE CREATE

    CMP AL, 2
    JE DEPOSIT

    CMP AL, 3
    JE WITHDRAW

    CMP AL, 4
    JE CHECK

    CMP AL, 5
    JE EXIT

    LEA DX, msgInvalid
    MOV AH, 09H
    INT 21H
    JMP START

CREATE:
    MOV balance, 0

    LEA DX, msgCreate
    MOV AH, 09H
    INT 21H

    JMP START

DEPOSIT:
    LEA DX, msgDeposit
    MOV AH, 09H
    INT 21H

    CALL INPUT_NUM
    MOV amount, AX

    MOV AX, balance
    ADD AX, amount
    MOV balance, AX

    JMP SHOW_BAL

WITHDRAW:
    LEA DX, msgWithdraw
    MOV AH, 09H
    INT 21H

    CALL INPUT_NUM
    MOV amount, AX

    MOV AX, balance
    CMP AX, amount
    JB NO_FUNDS

    SUB AX, amount
    MOV balance, AX

    JMP SHOW_BAL

NO_FUNDS:
    LEA DX, msgNoFunds
    MOV AH, 09H
    INT 21H
    JMP START

CHECK:

SHOW_BAL:
    LEA DX, msgBalance
    MOV AH, 09H
    INT 21H

    MOV AX, balance
    CALL PRINT_NUM

    JMP START

EXIT:
    MOV AH, 4CH
    INT 21H

MAIN ENDP

INPUT_NUM PROC
    MOV CX, 0

READ:
    MOV AH, 01H
    INT 21H

    CMP AL, 13
    JE DONE

    SUB AL, '0'

    MOV AH, 0
    MOV BX, AX

    MOV AX, CX
    MOV DX, 10
    MUL DX

    ADD AX, BX
    MOV CX, AX

    JMP READ

DONE:
    MOV AX, CX
    RET
INPUT_NUM ENDP

PRINT_NUM PROC
    MOV CX, 0
    MOV BX, 10

    CMP AX, 0
    JNE CONVERT

    MOV DL, '0'
    MOV AH, 02H
    INT 21H
    RET

CONVERT:
PUSH_LOOP:
    XOR DX, DX
    DIV BX
    PUSH DX
    INC CX

    CMP AX, 0
    JNE PUSH_LOOP

PRINT_LOOP:
    POP DX
    ADD DL, '0'

    MOV AH, 02H
    INT 21H

    LOOP PRINT_LOOP

    RET
PRINT_NUM ENDP

END MAIN