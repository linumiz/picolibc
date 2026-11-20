/*
 * SPDX-License-Identifier: BSD-3-Clause
 *
 * Copyright © 2026 Linumiz
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions
 * are met:
 *
 * 1. Redistributions of source code must retain the above copyright
 *    notice, this list of conditions and the following disclaimer.
 *
 * 2. Redistributions in binary form must reproduce the above
 *    copyright notice, this list of conditions and the following
 *    disclaimer in the documentation and/or other materials provided
 *    with the distribution.
 *
 * 3. Neither the name of the copyright holder nor the names of its
 *    contributors may be used to endorse or promote products derived
 *    from this software without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
 * "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
 * FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
 * COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT,
 * INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
 * (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
 * SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
 * HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT,
 * STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED
 * OF THE POSSIBILITY OF SUCH DAMAGE.
 */

/*
 * Interrupt vector table for BIV.VSS = 1: one 8-byte slot per priority.
 * Each slot saves the lower context and jumps to tricore_isr_<priority>,
 * which must be declared __attribute__((interrupt_handler)) so that it
 * ends with RSLCX and RFE.
 */

	.altmacro
	.macro	isr_slot n
	svlcx
	j	tricore_isr_\n
	.weak	tricore_isr_\n
	.set	tricore_isr_\n, tricore_halt_isr
	.endm

	.section .text.init.enter, "ax", @progbits
	.align	11
	.global	__weak_interrupt_vector
	.type	__weak_interrupt_vector, @function
__weak_interrupt_vector:
	/* Priority 0 never interrupts */
	j	tricore_halt_isr
	.align	3
	.set	prio, 1
	.rept	255
	isr_slot %prio
	.set	prio, prio + 1
	.endr
	.size	__weak_interrupt_vector, .-__weak_interrupt_vector
	.weak	__tricore_interrupt_vector
	.set	__tricore_interrupt_vector, __weak_interrupt_vector

	.section .text.interrupt.halt, "ax", @progbits
	.global	tricore_halt_isr
	.type	tricore_halt_isr, @function
	.align	1
tricore_halt_isr:
	j	.
	.size	tricore_halt_isr, .-tricore_halt_isr
