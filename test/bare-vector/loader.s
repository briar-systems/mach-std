# what stands in for the loader std.runtime.freestanding.x86_64 asks for: a multiboot
# image qemu enters in 32-bit protected mode, which maps the first GiB onto itself,
# enters long mode and jumps to `entry`, the address the link is given
    .code32
    .section .text
    .balign 4
    .long 0x1badb002, 0, -0x1badb002
    .globl _start
_start:
    movl $pdpt + 3, pml4
    movl $pd + 3, pdpt
    xorl %ecx, %ecx
1:  movl %ecx, %eax
    shll $21, %eax
    orl $0x83, %eax
    movl %eax, pd(, %ecx, 8)
    incl %ecx
    cmpl $512, %ecx
    jne 1b

    movl $pml4, %eax
    movl %eax, %cr3
    movl %cr4, %eax
    orl $0x20, %eax
    movl %eax, %cr4
    movl $0xc0000080, %ecx
    rdmsr
    orl $0x100, %eax
    wrmsr
    movl %cr0, %eax
    orl $0x80000001, %eax
    movl %eax, %cr0
    lgdt descriptor
    ljmp $8, $2f
    .code64
2:  movl $entry, %eax
    jmp *%rax

    .balign 8
gdt:
    .quad 0, 0x00209a0000000000
descriptor:
    .word . - gdt - 1
    .long gdt

    .section .bss
    .balign 4096
pml4: .skip 4096
pdpt: .skip 4096
pd:   .skip 4096
