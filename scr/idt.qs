struct @unaligment IDTEntry {
    int16 offset_low
    int16 selector
    int8  zero
    int8  type_attr
    int16 offset_high
}

struct @unaligment IDTPointer {
    int16 limit
    int32 base
}

IDTPointer idtp?

void idt_setGate(int32 num, int32 handler, int16 sel, byte flags) {
    IDTEntry* entry
    asm
    lea eax, [idt]
    mov [entry], eax
    asm 
    entry += num * typeof.IDTEntry
    entry.offset_low  = handler & 0xFFFF
    entry.offset_high = (handler >> 16) & 0xFFFF
    entry.selector    = sel
    entry.zero        = 0
    entry.type_attr   = flags
}

void idt_ripRemap()
{
    asm
    mov al, 0x11
    out 0x20, al
    out 0xA0, al

    mov al, 0x20        //IRQ0 -> 0x20
    out 0x21, al
    mov al, 0x28        //IRQ8 -> 0x28
    out 0xA1, al

    mov al, 0x04
    out 0x21, al
    mov al, 0x02
    out 0xA1, al

    mov al, 0x01
    out 0x21, al
    out 0xA1, al

    mov al, 0xFD
    out 0x21, al
    mov al, 0xFF
    out 0xA1, al
    asm
}

void idt_setGates()
{
    enumerator int32 i, 256
        idt_setGate(i, &()idt_EmpyteGate, 0x08, 0x8E)
}

void idt_EmpyteGate()
{
    asm
    pusha
    asm
    vga_puts(A"Error!")
    asm
    mov dx, 0x20
    mov al, 0x20
    out dx, al
    popa
    iretd
    asm
}

void idt_init()
{
    idtp.limit = (255 * typeof.IDTEntry) - 1
    asm
    lea eax, [idt]
    mov [idtp.base], eax
    lidt [idtp]
    asm
}

void idt_start()
{
    asm
    mov al, 0xFD//0x7F
    mov dx, 0x21
    out dx, al
    //mov dx, 0xA1
    //out dx, al
    sti
    asm
}


using section
{
asm
    idt rb 256 * sizeof.IDTEntry
asm
}
