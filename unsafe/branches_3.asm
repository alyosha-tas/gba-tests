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
        ; what happens when we switch back?
        mov     r2, 8
        mov     r2, 0xE
        mov     r3, 0xE
        adr     r5, f01a
        dw      0xE12F1F10  ; bx r1, r0  ; switches to Thumb mode
        dw      0xE12F3F12  ; bx r3, r2  ; switches to ARM mode
code16
align 2
        ; these next two instrucitons are already in the pipeline in ARM mode
        ; the first is executed (in thumb mode), the next is skipped
        mov     r1, 0
        mov     r2, 1
        ; this next instruction is in the pipeline in thumb mode
        ; but will be executed in ARM mode
        dh      0x0000
        ; we will be misaligned at this point, so fix that
        dh      0xEA00
        nop
        nop
code32
align 4
test:
        cmp     r1, 0
        beq     branches_passed
        bx      r5

f01a:
        mov     r12, r1
        bx r6  ; recover to ARM mode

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
