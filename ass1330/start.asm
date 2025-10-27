.section .text
    .global _start
    .type _start, @function

_start:
    # Align stack to 16 bytes (required by System V ABI)
    xorq %rbp, %rbp
    andq $-16, %rsp
    
    # Call start_game(5, 2)
    movl $5, %edi        # length = 5
    movl $2, %esi        # apples = 2
    call start_game

    # Exit with code 0
    xorl %edi, %edi      # exit(0)
    movl $60, %eax       # syscall number for exit
    syscall

.size _start, .-_start
