    .text
    .align 2
    .global _start
_start:
    mova gdrom_read, r0
    mov.l r4, @(0,r0)
    mov.l r5, @(4,r0)
    mov.l r6, @(8,r0)
    mov.l r7, @(12,r0)

    mov.l syscall_vector, r14
    mov.l @r14, r14

    ! Init gdrom syscall
    mov #3, r7
    jsr @r14
    mov #0, r6

    ! Queue gdrom reset
    mov #24, r4
    mov #0, r7
    jsr @r14
    mov #0, r6


    ! r0 is now the queued command
    mov r0, r13

    ! wait for gdrom to process the command
init_loop:
    ! Pump
    mov #2, r7
    jsr @r14
    mov #0, r6

    ! Check status
    mov r13, r4
    mova gdrom_status, r0
    mov r0, r5
    mov #1, r7
    jsr @r14
    mov #0, r6

    cmp/eq #2, r0
    bf init_loop

!!!! GDROM has been reset

    ! Queue PIO_READ
    mov #16, r4
    mova gdrom_read, r0
    mov r0, r5
    mov #0, r7
    jsr @r14
    mov #0, r6

    ! r0 is now the queued command
    mov r0, r13

read_loop:
    ! Pump
    mov #2, r7
    jsr @r14
    mov #0, r6

    ! Check status
    mov r13, r4
    mova gdrom_status, r0
    mov r0, r5
    mov #1, r7
    jsr @r14
    mov #0, r6

    cmp/eq #2, r0
    bf read_loop

    mov.l boot_vector, r0
    jmp @r0

.align 2
syscall_vector:
    .long 0x8C0000BC

boot_vector:
    .long 0x8C010000

gdrom_status:
    .long 0
    .long 0
    .long 0
    .long 0

gdrom_read:
    .long 0
    .long 0
    .long 0
    .long 0
