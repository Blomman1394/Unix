# Snake Game Implementation in x86-64 Assembly (AT&T Syntax)

.section .data
    .set BOARD_WIDTH, 40
    .set BOARD_HEIGHT, 20
    .set SNAKE_CHAR, 'o'
    .set APPLE_CHAR, '*'
    .set HEAD_CHAR, '@'
    .set DIR_UP, 259
    .set DIR_DOWN, 258
    .set DIR_LEFT, 260
    .set DIR_RIGHT, 261
    .set MAX_LENGTH, 100
    .set DELAY, 100000
    .set BORDER_CHAR, '#'

.section .bss
    .lcomm snake_length, 4
    .lcomm apple_count, 4
    .lcomm curr_direction, 4
    .lcomm game_over, 4
    .lcomm score, 4
    .lcomm snake_x, MAX_LENGTH*4
    .lcomm snake_y, MAX_LENGTH*4
    .lcomm apple_x, 10*4
    .lcomm apple_y, 10*4

.section .text
    .global start_game
    .type start_game, @function

start_game:
    pushq %rbp
    movq %rsp, %rbp
    subq $8, %rsp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15

    # Store parameters
    leaq snake_length(%rip), %rax
    movl %edi, (%rax)
    leaq apple_count(%rip), %rax
    movl %esi, (%rax)

    # Initialize direction to right
    movl $DIR_RIGHT, %eax
    leaq curr_direction(%rip), %rcx
    movl %eax, (%rcx)
    
    # Initialize game_over and score to 0
    xorl %eax, %eax
    leaq game_over(%rip), %rcx
    movl %eax, (%rcx)
    leaq score(%rip), %rcx
    movl %eax, (%rcx)

    # Initialize snake at center of board
    movl $BOARD_WIDTH, %eax
    shrl $1, %eax
    leaq snake_x(%rip), %rcx
    movl %eax, (%rcx)
    
    movl $BOARD_HEIGHT, %eax
    shrl $1, %eax
    leaq snake_y(%rip), %rcx
    movl %eax, (%rcx)

    # Initialize body segments
    leaq snake_length(%rip), %rax
    movl (%rax), %r8d
    cmpl $1, %r8d
    jle init_done
    
    leaq snake_x(%rip), %rcx
    leaq snake_y(%rip), %rdx
    movl (%rcx), %r9d
    movl (%rdx), %r10d
    movl $1, %r11d
init_body:
    decl %r9d
    movl %r9d, (%rcx, %r11, 4)
    movl %r10d, (%rdx, %r11, 4)
    incl %r11d
    cmpl %r8d, %r11d
    jl init_body

init_done:
    call board_init
    call place_apples

game_loop:
    leaq game_over(%rip), %rax
    movl (%rax), %eax
    testl %eax, %eax
    jnz exit_game

    call board_get_key
    cmpl $-1, %eax
    je no_key
    
    cmpl $27, %eax
    je exit_game
    cmpl $'q', %eax
    je exit_game

    call update_direction

no_key:
    call move_snake
    call check_collisions
    call draw_board
    
    movl $DELAY, %edi
    call usleep
    
    jmp game_loop

exit_game:
    call game_exit
    
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    addq $8, %rsp
    popq %rbp
    ret

update_direction:
    pushq %rbp
    movq %rsp, %rbp
    
    leaq curr_direction(%rip), %rcx
    movl (%rcx), %ecx
    
    cmpl $DIR_UP, %eax
    je set_up
    cmpl $DIR_DOWN, %eax
    je set_down
    cmpl $DIR_LEFT, %eax
    je set_left
    cmpl $DIR_RIGHT, %eax
    je set_right
    jmp update_done

set_up:
    cmpl $DIR_DOWN, %ecx
    je update_done
    movl $DIR_UP, %eax
    leaq curr_direction(%rip), %rcx
    movl %eax, (%rcx)
    jmp update_done
    
set_down:
    cmpl $DIR_UP, %ecx
    je update_done
    movl $DIR_DOWN, %eax
    leaq curr_direction(%rip), %rcx
    movl %eax, (%rcx)
    jmp update_done
    
set_left:
    cmpl $DIR_RIGHT, %ecx
    je update_done
    movl $DIR_LEFT, %eax
    leaq curr_direction(%rip), %rcx
    movl %eax, (%rcx)
    jmp update_done
    
set_right:
    cmpl $DIR_LEFT, %ecx
    je update_done
    movl $DIR_RIGHT, %eax
    leaq curr_direction(%rip), %rcx
    movl %eax, (%rcx)

update_done:
    popq %rbp
    ret

move_snake:
    pushq %rbp
    movq %rsp, %rbp
    
    call move_body
    
    leaq snake_x(%rip), %rax
    movl (%rax), %ebx
    leaq snake_y(%rip), %rax
    movl (%rax), %ecx
    
    leaq curr_direction(%rip), %rax
    movl (%rax), %edx
    
    cmpl $DIR_UP, %edx
    je move_up
    cmpl $DIR_DOWN, %edx
    je move_down
    cmpl $DIR_LEFT, %edx
    je move_left
    cmpl $DIR_RIGHT, %edx
    je move_right
    jmp move_done

move_up:
    decl %ecx
    jmp move_done
    
move_down:
    incl %ecx
    jmp move_done
    
move_left:
    decl %ebx
    jmp move_done
    
move_right:
    incl %ebx

move_done:
    leaq snake_x(%rip), %rax
    movl %ebx, (%rax)
    leaq snake_y(%rip), %rax
    movl %ecx, (%rax)
    
    popq %rbp
    ret

move_body:
    pushq %rbp
    movq %rsp, %rbp
    
    leaq snake_length(%rip), %rax
    movl (%rax), %ecx
    cmpl $1, %ecx
    jle body_done
    
    leaq snake_x(%rip), %rax
    leaq snake_y(%rip), %rdx
    
    decl %ecx
body_loop:
    movl %ecx, %r8d
    decl %r8d
    
    movl (%rax, %r8, 4), %r9d
    movl %r9d, (%rax, %rcx, 4)
    
    movl (%rdx, %r8, 4), %r9d
    movl %r9d, (%rdx, %rcx, 4)
    
    decl %ecx
    testl %ecx, %ecx
    jnz body_loop

body_done:
    popq %rbp
    ret

place_apples:
    pushq %rbp
    movq %rsp, %rbp
    subq $8, %rsp
    pushq %rbx
    pushq %r12
    
    leaq apple_count(%rip), %rax
    movl (%rax), %ebx
    xorl %r12d, %r12d

place_loop:
    cmpl %ebx, %r12d
    jge place_done
    
    movl %r12d, %edi
    call replace_apple
    
    incl %r12d
    jmp place_loop

place_done:
    popq %r12
    popq %rbx
    addq $8, %rsp
    popq %rbp
    ret

draw_board:
    pushq %rbp
    movq %rsp, %rbp
    subq $8, %rsp
    pushq %rbx
    pushq %r12
    pushq %r13
    
    # Draw top border
    movl $-1, %r12d
draw_top_border:
    incl %r12d
    cmpl $BOARD_WIDTH, %r12d
    jg draw_sides
    
    movl %r12d, %edi
    movl $-1, %esi
    movl $BORDER_CHAR, %edx
    call board_put_char
    jmp draw_top_border

draw_sides:
    xorl %r13d, %r13d
clear_y:
    cmpl $BOARD_HEIGHT, %r13d
    jge draw_bottom_border
    
    # Draw left border
    movl $-1, %edi
    movl %r13d, %esi
    movl $BORDER_CHAR, %edx
    call board_put_char
    
    # Clear row
    xorl %r12d, %r12d
clear_x:
    cmpl $BOARD_WIDTH, %r12d
    jge draw_right_border
    
    movl %r12d, %edi
    movl %r13d, %esi
    movl $' ', %edx
    call board_put_char
    
    incl %r12d
    jmp clear_x

draw_right_border:
    # Draw right border
    movl $BOARD_WIDTH, %edi
    movl %r13d, %esi
    movl $BORDER_CHAR, %edx
    call board_put_char
    
    incl %r13d
    jmp clear_y

draw_bottom_border:
    # Draw bottom border
    movl $-1, %r12d
draw_bottom_loop:
    incl %r12d
    cmpl $BOARD_WIDTH, %r12d
    jg draw_apples
    
    movl %r12d, %edi
    movl $BOARD_HEIGHT, %esi
    movl $BORDER_CHAR, %edx
    call board_put_char
    jmp draw_bottom_loop

draw_apples:
    leaq apple_count(%rip), %rax
    movl (%rax), %ebx
    xorl %r12d, %r12d
draw_apple_loop:
    cmpl %ebx, %r12d
    jge draw_snake
    
    leaq apple_x(%rip), %rax
    movl (%rax, %r12, 4), %edi
    leaq apple_y(%rip), %rax
    movl (%rax, %r12, 4), %esi
    movl $APPLE_CHAR, %edx
    call board_put_char
    
    incl %r12d
    jmp draw_apple_loop

draw_snake:
    leaq snake_x(%rip), %rax
    movl (%rax), %edi
    leaq snake_y(%rip), %rax
    movl (%rax), %esi
    movl $HEAD_CHAR, %edx
    call board_put_char
    
    leaq snake_length(%rip), %rax
    movl (%rax), %ebx
    cmpl $1, %ebx
    jle draw_done
    
    movl $1, %r12d
draw_body:
    cmpl %ebx, %r12d
    jge draw_done
    
    leaq snake_x(%rip), %rax
    movl (%rax, %r12, 4), %edi
    leaq snake_y(%rip), %rax
    movl (%rax, %r12, 4), %esi
    movl $SNAKE_CHAR, %edx
    call board_put_char
    
    incl %r12d
    jmp draw_body

draw_done:
    popq %r13
    popq %r12
    popq %rbx
    addq $8, %rsp
    popq %rbp
    ret

check_collisions:
    pushq %rbp
    movq %rsp, %rbp
    
    leaq snake_x(%rip), %rax
    movl (%rax), %ecx
    leaq snake_y(%rip), %rax
    movl (%rax), %edx

    testl %ecx, %ecx
    jl set_game_over
    cmpl $BOARD_WIDTH, %ecx
    jge set_game_over
    
    testl %edx, %edx
    jl set_game_over
    cmpl $BOARD_HEIGHT, %edx
    jge set_game_over
    
    call check_self_collision
    call check_apple_collision
    
    jmp collision_done

set_game_over:
    movl $1, %eax
    leaq game_over(%rip), %rcx
    movl %eax, (%rcx)

collision_done:
    popq %rbp
    ret

check_self_collision:
    pushq %rbp
    movq %rsp, %rbp
    pushq %rbx
    
    leaq snake_x(%rip), %rax
    movl (%rax), %r8d
    leaq snake_y(%rip), %rax
    movl (%rax), %r9d
    
    leaq snake_length(%rip), %rax
    movl (%rax), %ebx
    cmpl $2, %ebx
    jl self_done
    
    movl $1, %ecx
self_loop:
    cmpl %ebx, %ecx
    jge self_done
    
    leaq snake_x(%rip), %rax
    movl (%rax, %rcx, 4), %r10d
    leaq snake_y(%rip), %rax
    movl (%rax, %rcx, 4), %r11d
    
    cmpl %r8d, %r10d
    jne self_next
    cmpl %r9d, %r11d
    jne self_next
    
    movl $1, %eax
    leaq game_over(%rip), %rcx
    movl %eax, (%rcx)
    jmp self_done

self_next:
    incl %ecx
    jmp self_loop

self_done:
    popq %rbx
    popq %rbp
    ret

check_apple_collision:
    pushq %rbp
    movq %rsp, %rbp
    pushq %rbx
    
    leaq snake_x(%rip), %rax
    movl (%rax), %r8d
    leaq snake_y(%rip), %rax
    movl (%rax), %r9d
    
    leaq apple_count(%rip), %rax
    movl (%rax), %ebx
    xorl %ecx, %ecx
    
apple_check_loop:
    cmpl %ebx, %ecx
    jge apple_done
    
    leaq apple_x(%rip), %rax
    movl (%rax, %rcx, 4), %r10d
    leaq apple_y(%rip), %rax
    movl (%rax, %rcx, 4), %r11d
    
    cmpl %r8d, %r10d
    jne apple_next
    cmpl %r9d, %r11d
    jne apple_next
    
    call grow_snake
    
    movl %ecx, %edi
    call replace_apple
    
    leaq score(%rip), %rax
    movl (%rax), %edx
    incl %edx
    movl %edx, (%rax)
    
    jmp apple_done

apple_next:
    incl %ecx
    jmp apple_check_loop

apple_done:
    popq %rbx
    popq %rbp
    ret

grow_snake:
    pushq %rbp
    movq %rsp, %rbp
    
    leaq snake_length(%rip), %rax
    movl (%rax), %edx
    cmpl $MAX_LENGTH, %edx
    jge grow_done
    
    incl %edx
    movl %edx, (%rax)

grow_done:
    popq %rbp
    ret

replace_apple:
    pushq %rbp
    movq %rsp, %rbp
    subq $8, %rsp
    pushq %rbx
    
    movl %edi, %ebx
    
    call rand
    movl $BOARD_WIDTH, %ecx
    xorl %edx, %edx
    divl %ecx
    
    leaq apple_x(%rip), %rax
    movl %edx, (%rax, %rbx, 4)
    
    call rand
    movl $BOARD_HEIGHT, %ecx
    xorl %edx, %edx
    divl %ecx
    
    leaq apple_y(%rip), %rax
    movl %edx, (%rax, %rbx, 4)
    
    popq %rbx
    addq $8, %rsp
    popq %rbp
    ret

.size start_game, .-start_game
