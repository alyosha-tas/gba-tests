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

        adr     r3, .user_data
        b       branches


.user_data:
        dw      0x00000081
        dw      0x00000042
        dw      0x000000F0
        dw      0x00000001

branches:
        ; Tests Bx with LDM^ edge cases
        mov     r8, 0x21
        mov     r9, 0x48
        mov     r2, 0xF0000000
        add     r2, 0x11
        msr     cpsr, r2
        adr     r5, t02
        adr     r6, f01
        dw      0xE12F1F10  ; bx r1, r0  ; switches to Thumb mode
        ; with no pipeline flush, the LDM^ should activate the LDM^ glitch
        ; are any Thumb instructions effected?
        ldm     r3, {r8, r9}^
        ; the following instructions will be executed in thumb mode but without
        ; a pipeline clear, check basics
code16
align 2
        add     r8, r9
        ; this was the second 16 bit half of the prior 32 bit instruction read
        ; so it should be skipped
        nop
        ; these should run as normal
        mov     r4, 195
        cmp     r8, r4
        bne     f01a
        bx      r5

f01a:
        mov     r2, 1
        mov     r12, r2
        bx r6  ; recover to ARM mode
code32
align 4
f01:
        b       eval

t02:
        ; do the same thing but with CMP
        mov     r8, 0
        adr     r5, branches_passed
        adr     r6, f02
        dw      0xE12F1F10  ; bx r1, r0  ; switches to Thumb mode
        ldm     r3, {r8, r9}^
code16
align 2
        cmp     r9, r8
        nop
        ; negative flag should now be set (previously it was clear)
        bpl     f02a
        bx      r5

f02a:
        mov     r2, 2
        mov     r12, r2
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
        mov     r2, r12
        mov     r1, 0x1F
        msr     cpsr, r1
        mov     r12, r2
        m_vsync
        m_test_eval r12

idle:
        b       idle

include '../lib/text.asm'
