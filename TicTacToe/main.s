.section .text

.equ current_player, r4

.global _start
.type _start, %function
_start:
	ldr r4,='X' // current_player
	mov r5,#0    // total number of moves done


	3:
	bl nexturn
	add r5, r5, #1 // update number of moves done

	bl checkwin
	cmp r0, #1
	beq 1f // win
	cmp r5, #9
	beq 2f // tie (9 moves done and no win means a tie)
	// nothing of interest happened
	// change current player
	cmp r4,#'X'
	moveq r4,#'O'
	movne r4,#'X'
	// repeat
	b 3b
	
	1:
	// win
	ldr r0, =win
	ldr r1, =win_len
	strb r4, [r0, +#winpos]
	bl print
	b 4f

	2:
	// tie
	ldr r0, =tie
	ldr r1, =tie_len
	bl print


	4:
	mov r7, #0x1			// Prepare for exit syscall
	mov r0, #0
	swi 0


.global nexturn
.type nexturn, %function
nexturn:
/* Arguments:
   None

   Return:
   None
   
   Only modifies board after accepting next turn from the user
   Does not change current_player
*/
	stmfd sp!, {lr}	

	// r0: pointer
	// r1: length of string

	ldr r0, =board
	ldr r1, =board_len
	bl print


	1:
	ldr r0, =prompt
	ldr r1, =prompt_len
	strb r4, [r0, #promptpos] // current_player
	bl print

	ldr r0, =ibuf
	ldr r1, =ibuf_size
	mov r12, r0
	bl read

	// r2: input character
	ldrb r2, [r12] 	  // first character in the input
	sub r2, r2, #'1'  // now r2 is between 0 and 8 (ideally)

	rsbs r12, r2, #8
	// if C = 0 that means r2 > 8 so invalid move 
	bcc 2f // branch if c = 0 (invalid move) (borrow occured)

	ldr r0, =board   // pointer to board
	ldr r3, =cell_vectors   // pointer to cell vectors array
	
	ldrb r12, [r3, +r2] // r12 store the cell vector
	ldrb r1, [r0, +r12] // r1 stores the board character
	
	// check if r12 is 'X' or 'O'
	cmp r1, #'X'
	cmpne r1, #'O' // if r1 != 'X' do this
	
	beq 2f // branch if its equal to one of those (invalid move)
	
	// its a valid move!

	// update board
	strb r4, [r0, +r12] // current_player
	
	// done

	ldmfd sp!, {lr}
	bx lr // return

	2:
	// invalid move
	ldr r0, =error
	ldr r1, =error_len
	bl print

	b 1b

.global checkwin
.type checkwin, %function
checkwin:
/* Arguments:
   None
  
   Returns:
   R0 = 1, if current_player (r4) has won
   R0 = 0, if current_player (r4) did not win
*/
	stmfd sp!, {r5, r6, r7}

	ldr r0, =win_vectors
	ldr r1, =win_vectors_end
	ldr r2, =cell_vectors
	ldr r3, =board
	mov r6, #0 // index
	mov r7, #0 // favorable characters
	1:
	cmp r0, r1
	// if borrowing occurs in this subtraction (c=0), we are good
	movcs r0, #0
	bcs 5f //now r0 >= r1 so break: return False
	
	ldrb r5, [r0], +#1 // r5 = cell index, increment win_vectors pointer
	ldrb r5, [r2, +r5] // r5 = board index
	ldrb r5, [r3, +r5] // r5 = character

	cmp r4, r5
	addeq r7, r7, #1 

	add r6, r6, #1
	cmp r6, #3
	bne 1b
	
	mov r6, #0
	cmp r7, #3
	moveq r0, #1	
	movne r7, #0
	bne 1b

	5:
	ldmfd sp!, {r5, r6, r7}
	bx lr


.global read
.type read, %function
read:
/* Arguments:
   R0: Pointer to buffer
   R1: Buffer size

   Returns:
   R0: Number of characters read
*/
	stmfd sp!, {r7}
	
	mov r2, r1			// Buffer size
	mov r1, r0			// Pointer to buffer
	mov r0, #0			// File descriptor 0 (stdin)
	mov r7, #0x03			// Prepare for syscall (write)

	swi #0

	ldmfd sp!, {r7}

	bx lr
	

.global print
.type print, %function
print:
/* Arguments:
   R0: Pointer to string
   R1: Length of string

   Returns:
   None
*/ 
	stmfd sp!, {r7}			// Preserve value of r7
	
	mov r2, r1			// Length of string
	mov r1, r0			// Pointer to string
	mov r0, #1			// File descriptor 1 (stdout)
	mov r7, #0x04  			// Prepare for syscall (write)

	swi #0

	ldmfd sp!, {r7}

	bx lr


.section .data
	board:
	.ascii "\n"			// 1  
	.ascii "+---+---+---+\n"	// 15 (14 each line)
	.ascii "| 1 | 2 | 3 |\n"	// 29
	.ascii "+---+---+---+\n"	// 43
	.ascii "| 4 | 5 | 6 |\n"	// 57
	.ascii "+---+---+---+\n"	// 71
	.ascii "| 7 | 8 | 9 |\n"
	.ascii "+---+---+---+\n\n\0"
	board_end:
	
	.equ board_len, board_end - board


	.equ pos1, 17
	.equ pos2, 21
	.equ pos3, 25
	.equ pos4, 45
	.equ pos5, 49
	.equ pos6, 53
	.equ pos7, 73
	.equ pos8, 77
	.equ pos9, 81

	cell_vectors:
	.byte pos1, pos2, pos3, pos4, pos5, pos6, pos7, pos8, pos9

	/* 0  1  2
           3  4  5
           6  7  8
	*/
	// 8 vectors present
	win_vectors:
	.byte 0, 1, 2
	.byte 3, 4, 5
	.byte 6, 7, 8
	.byte 0, 3, 6
	.byte 1, 4, 7
	.byte 2, 5, 8
	.byte 0, 4, 8
	.byte 2, 4, 6
	win_vectors_end:


	prompt:
	.ascii "Player _ Turn: \0"
	prompt_end:

	.equ prompt_len, prompt_end - prompt

	.equ promptpos, 7

	error:
	.ascii "Invalid move.\n\0"
	error_end:

	.equ error_len, error_end - error

	win:
	.ascii "Player _ has won!\n\0"
	win_end:

	.equ win_len, win_end - win

	.equ winpos, 7 

	tie:
	.ascii "Its a tie.\n\0"
	tie_end:

	.equ tie_len, tie_end - tie

	.equ ibuf_size, 30

	ibuf:
	.space ibuf_size





