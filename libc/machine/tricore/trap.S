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
 * Trap vector table, one 32-byte slot per trap class. Each slot saves
 * the lower context and calls tricore_<class>_trap(tin, return address).
 * A handler that returns resumes at the return address, which for most
 * traps is the faulting instruction.
 */

	.section .text.init.enter, "ax", @progbits
	.align	8
	.global	__weak_trap_vector
	.type	__weak_trap_vector, @function
__weak_trap_vector:
	.irp	name, mmu, protection, instruction, context, bus, assertion, syscall, nmi
	svlcx
	mov	%d4, %d15
	mov.d	%d5, %a11
	call	tricore_\name\()_trap
	rslcx
	rfe
	.align	5
	.endr
	.size	__weak_trap_vector, .-__weak_trap_vector
	.weak	__tricore_trap_vector
	.set	__tricore_trap_vector, __weak_trap_vector

	.section .text.trap.halt, "ax", @progbits
	.global	tricore_halt_trap
	.type	tricore_halt_trap, @function
	.align	1
tricore_halt_trap:
	j	.
	.size	tricore_halt_trap, .-tricore_halt_trap

	.irp	name, mmu, protection, instruction, context, bus, assertion, syscall, nmi
	.weak	tricore_\name\()_trap
	.set	tricore_\name\()_trap, tricore_halt_trap
	.endr
