format binary as 'gba'

include '../lib/constants.inc'
include '../lib/macros.inc'

macro m_exit test {
        m_half  r12, test
        b       eval
}

header:
        include '../lib/header.asm'

main:
        m_test_init

        ; Reset test register
        mov     r12, 0

branches:
        ; Tests for branch operations
        ; test whether BX with rd != r15 can switch into Thumb mode
        mov     r2, 8
        adr     r5, t02
        adr     r6, f01
        dw      0xE12F1F10  ; bx r1, r0  ; switches to Thumb mode
        nop
        ; the following instructions will be executed in thumb mode but without
        ; a pipeline clear, check basics
code16
align 2
        mov     r1, 0
        ; this was the second 16 bit half of the prior 32 bit instruction read
        ; so it should be skipped
        mov     r2, 1
        ; these should run as normal
        mov     r3, 2
        add     r2, r3
        mov     r4, 10
        cmp     r2, r4
        bne     f01a
        bx      r5

f01a:
        mov     r12, r2
        bx r6  ; recover to ARM mode
code32
align 4
f01:
        b       eval

t02:
        ; do the same thing but check timing
        mov     r6, MEM_GAMEPAK0
        ; start timer 0
        mov     r5, r6
        mov     r4, MEM_IO
        add     r4, REG_TIM0CNT
        mov     r2, 0x800000
        add     r2, 9
        str     r2, [r4]

        mov     r2, 8
        adr     r5, branches_passed
        adr     r6, f02
        dw      0xE12F1F10  ; bx r1, r0  ; switches to Thumb mode
        nop
code16
align 2
        mov     r1, 0
        mov     r2, 1
        mov     r3, 2

        mov     r7, 0xFF
        ldr     r3, [r4]
        and     r3, r7
        cmp     r3, 49
        bne     f02a
        bx      r5


f02a:
        mov     r12, r3
        bx r6  ; recover to ARM mode
code32
align 4
f02:
        b       eval

code32
align 4

branches_passed:
        mov     r12, 0

eval:
        m_vsync
        m_test_eval r12

idle:
        b       idle

include '../lib/text.asm'
