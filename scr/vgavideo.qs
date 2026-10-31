
const VGADEFAULTCOLOR = 0x07//F || A
const videobufferStart = 0xB8000
int32 videobufferX
const videobufferX = 80
const videobufferY = 25
int32 videobuffer
int32 videobuffer_x
int32 videobuffer_y


enum vga_color {
    BLINKING = 0x80,
    //+RGB++++
    BACKGROUND_RED   = 0x40,
    BACKGROUND_GREEN = 0x20,
    BACKGROUND_BLUE  = 0x10,
    //++++-RGB
    BRIGHT = 8,
    RED    = 4,
    GREEN  = 2,
    BLUE   = 1
}

void vgavideoInit()
{
    //videobufferXPopEax()
    //vga_cursorEnable()
    videobuffer = videobufferStart
}

void vga_putsl (byte* str)
{
    vga_puts (str)
    vga_newLine()
}
void vga_putsl (int32 value)
{
    vga_puts (value)
    vga_newLine()
}
void vga_putsl (byte* str, int32 color)
{
    vga_puts (str, color | vga_color.BRIGHT)
    vga_newLine()
}
void vga_putsl (int32 value, int32 color)
{
    vga_puts (value, color | vga_color.BRIGHT)
    vga_newLine()
}

void vga_putsc (byte* str, int32 color)
{
    asm
    mov esi, [str]
    asm
    vga_printString(color | vga_color.BRIGHT)
}
void vga_puts (byte* str)
{
    asm
    mov esi, [str]
    asm
    vga_printString(VGADEFAULTCOLOR)
}

void vgaclear ()
{
    int32 bytes = videobufferX * videobufferY
    int32 start = videobufferStart
    asm
    mov ecx, [start]
    asm
    loop ..bytes
    {
        asm
        mov word [ecx], 0x0800
        add ecx, 2
        asm
    }
    videobuffer = videobufferStart
    videobuffer_x = 0
    videobuffer_y = 0
}

void vga_newLine ()
{
    videobuffer_x = 0
    videobuffer_y++
    videobuffer = videobufferStart + (videobuffer_y * videobufferX) * 2

    if (videobuffer_y >= videobufferY)
    {
        videobuffer_x = 0
        videobuffer_y = -1
        vgaclear()
    }
}

void outb (word port, byte inp)
{
    asm
    mov dx, word [port]
    mov al, byte [inp]
    out dx, al
    asm
}
byte inb (word port)
{
    byte resualt
    asm
    mov dx, word [port]
    in al, dx
    mov byte [resualt], al
    asm
    return resualt
}

void vga_cursorEnable() {

    outb(0x3D4, 0x0A)

    outb(0x3D5, (inb(0x3D5) & 0xC0) | 13)

    outb(0x3D4, 0x0B)

    outb(0x3D5, (inb(0x3D5) & 0xE0) | 14)
}


void vga_cursorSet ()
{
    int32 position = videobuffer_y * videobufferX + videobuffer_x
    byte highbyte = (position >> 8) & 0xFF
    byte lowbyte  = position & 0xFF
    
    asm
    //outb(0x3D4, 0x0E)
    mov dx, 0x3D4
    mov al, 0x0E
    out dx, al
    
    mov dx, 0x3D5
    mov al, byte [highbyte]
    out dx, al

    //outb(0x3D4, 0x0F)
    mov dx, 0x3D4
    mov al, 0x0F
    out dx, al
    
    mov dx, 0x3D5
    mov al, byte [lowbyte]
    out dx, al
    asm
}

void vga_puts (int32 value, int32 color)
{
    int32 len

    int32 temp
    int32 negative
    
    asm
    mov eax, [value]
    cmp eax, 0
    jge .print_int.pass
    
    mov eax, [value]
    neg eax
    mov [value], eax
    mov [negative], 1
    
    .print_int.pass:
    asm
    
    
    temp = value
    iter 20
    {
        if (temp >= 10)
        {
           temp /= 10
           len++
        }
    }
    len++
    
    int32 _char
    
    temp = value
    byte* _v
    int32* __v
    asm
    sub esp, 32
    mov [_v], esp
    asm
    __v = _v

    byte* _v2 = (_v + len+negative) - 1
    if negative == 1
        asm
        mov eax, [_v]
        mov ecx, 45
        mov byte [eax], cl
        asm// 45 == '-'
    
    
    enumerator int32 i, len
    {
        _char = (temp % 10) + 48
        asm
        mov eax, [_v2]
        mov ecx, [_char]
        mov byte [eax], cl
        asm
        
        _v2--
        temp /= 10
    }
    
    asm
    mov esi, [_v]
    asm
    vga_printString (color)
    asm
    add esp, 32
    asm
}

void vga_puts (int32 value)
{
    int32 len

    int32 temp
    int32 negative
    
    asm
    mov eax, [value]
    cmp eax, 0
    jge .print_int.pass
    
    mov eax, [value]
    neg eax
    mov [value], eax
    mov [negative], 1
    
    .print_int.pass:
    asm
    
    
    temp = value
    iter 20
    {
        if (temp >= 10)
        {
           temp /= 10
           len++
        }
    }
    len++
    
    int32 _char
    
    temp = value
    byte* _v
    int32* __v
    asm
    sub esp, 32
    mov [_v], esp
    asm
    __v = _v
    
    
    byte* _v2 = (_v + len+negative) - 1
    if negative == 1
        asm
        mov eax, [_v]
        mov ecx, 45
        mov byte [eax], cl
        asm// 45 == '-'
    
    
    enumerator int32 i, len
    {
        _char = (temp % 10) + 48
        asm
        mov eax, [_v2]
        mov ecx, [_char]
        mov byte [eax], cl
        asm
        
        _v2--
        temp /= 10
    }
    
    asm
    mov esi, [_v]
    asm
    vga_printString (VGADEFAULTCOLOR)
    asm
    add esp, 32
    asm
}


void vga_put(int32 str)
{
    int32 color = VGADEFAULTCOLOR
    asm
    mov al, byte [str]
    mov edi, [videobuffer]
     mov bl, byte [color]
    mov ah, bl
    mov word [edi], ax
    asm
    videobuffer_x++
    if (videobuffer_x >= videobufferX)
    {
        videobuffer_x = 0
        videobuffer_y++
    }
    videobuffer = videobufferStart + (videobuffer_y * videobufferX + videobuffer_x) * 2
    if (videobuffer_y >= videobufferY)
    {
        videobuffer_x = 0
        videobuffer_y = -1
        vgaclear()
    }
    vga_cursorSet()
}
/*
void vga_put(byte* str)
{
    int32 color = VGADEFAULTCOLOR
    asm
    mov ecx,     [str]
    mov al, byte [ecx]
    mov edi, [videobuffer]
    mov ah, byte [color]
    mov word [videobuffer], ax
    asm
    videobuffer_x++
    videobuffer += 2
    if (videobuffer_x >= videobufferX)
    {
        videobuffer = videobufferStart + (++videobuffer_y * videobufferX) * 2
        videobuffer_x = 0
    }
    if (videobuffer_y >= videobufferY)
    {
        videobuffer_x = 0
        videobuffer_y = -1
        vgaclear()
    }
}
*/
void vga_put(byte* str, int32 color)
{
    asm
    mov ecx,     [str]
    mov al, byte [ecx]
    mov edi, [videobuffer]
    mov bl, byte [color]
    mov ah, bl
    mov word [videobuffer], ax
    asm
    videobuffer_x++
    if (videobuffer_x >= videobufferX)
    {
        videobuffer_x = 0
        videobuffer_y++
    }
    videobuffer = videobufferStart + (videobuffer_y * videobufferX + videobuffer_x) * 2
    if (videobuffer_y >= videobufferY)
    {
        videobuffer_x = 0
        videobuffer_y = -1
        vgaclear()
    }
    vga_cursorSet()
}

void vga_printString (int32 color)
{
    int32 istr
    int32 temp_videobuffer
    asm
    push eax
    push edi
    mov edi, [videobuffer] // VGA_MEM
    xor ecx, ecx
 .print_string.next:
    //cld
    //lodsb
    mov al, [esi]
    inc esi
    test al, al
    jz .print_string.done
    mov bl, byte [color]//0x0A //VGA_ATTR
    mov ah, bl
    mov byte [istr], al
    push eax
    push ecx
    push edi
    asm
    if istr == 13
    {}
    else-if istr == 10
    {
        videobuffer_x = 0
        videobuffer_y++
        videobuffer = videobufferStart + (videobuffer_y * videobufferX) * 2
        asm
        mov edi, [videobuffer]
        asm
    } else {
        asm
        pop edi
        pop ecx
        pop eax
        mov [edi], ax
        add edi, 2
        inc ecx
        inc [videobuffer_x]
        push eax
        push ecx
        push edi
        asm
        if (videobuffer_x >= videobufferX)
        {
            videobuffer_x = 0
            videobuffer_y++
            videobuffer = videobufferStart + (videobuffer_y * videobufferX) * 2
            asm
            mov edi, [videobuffer]
            asm
        }
        asm
        pop edi
        pop ecx
        pop eax
        jmp .print_string.next
        asm
    }
    asm
    pop edi
    pop ecx
    pop eax
    jmp .print_string.next
 .print_string.done:
    mov [temp_videobuffer], ecx
    asm
    
    videobuffer = videobufferStart + (videobuffer_y * videobufferX + videobuffer_x) * 2

    if (videobuffer_y >= videobufferY)
    {
        videobuffer_x = 0
        videobuffer_y = -1
        vgaclear()
    }
    vga_cursorSet()
    asm
    pop edi
    pop eax
    asm
}

