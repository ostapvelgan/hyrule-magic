/* SPDX-License-Identifier: GPL-3.0-only
 * Actor thunk/MOD0 layout adapted from MelianLuthien / Wayfarer (GPLv3).
 * PixelSage — Hyrule HUD Suite; sourced replacement 2026-11-21.
 * This is new replacement build source, not recovered historical source.
 */
.section .text.entry,"ax"
.global _start
_start:
    ret
    .word im_mod0

.section .text.thunk,"ax"
.balign 16
.global im_actor_thunk
im_actor_thunk:
    sub sp, sp, #0x60
    stp x0, x1, [sp]
    stp x2, x3, [sp, #16]
    stp x4, x5, [sp, #32]
    stp x6, x7, [sp, #48]
    stp x29, x30, [sp, #64]
    str x8, [sp, #80]
    bl im_tick
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #16]
    ldp x4, x5, [sp, #32]
    ldp x6, x7, [sp, #48]
    ldp x29, x30, [sp, #64]
    ldr x8, [sp, #80]
    add sp, sp, #0x60
    adrp x16, im_resume
    ldr x16, [x16, :lo12:im_resume]
    br x16

.section .data.mod0,"aw"
.balign 8
im_mod0:
    .ascii "MOD0"
    .word im_dynamic - im_mod0
    .word __bss_start - im_mod0
    .word __bss_end - im_mod0
    .word 0
    .word 0
    .word im_runtime_object - im_mod0
.balign 8
im_dynamic:
    .quad 7, im_rela
    .quad 8, 0
    .quad 9, 24
    .quad 0x6ffffff9, 0
    .quad 6, im_symtab
    .quad 11, 24
    .quad 5, im_strtab
    .quad 10, 4
    .quad 4, im_hash
    .quad 12, im_init
    .quad 0, 0

.section .bss.modobj,"aw",@nobits
.balign 16
im_runtime_object:
    .zero 0x400

.section .rodata.dyn,"a"
.balign 8
im_symtab: .zero 24
im_strtab: .zero 4
im_hash: .word 1, 1, 0, 0
im_rela:
