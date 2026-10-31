const VGA_MEM = 0xB8000
const VGA_ATTR = 0x0F

asm
 start:
 //mov edi, 0xB8000
 //mov ecx, 2000
 //mov ax, 0x0F20
 //rep stosw
 call main
 jmp $
 ret
asm

const testOs = false

void main ()
{
    // NO INTS
    @cli@

    // Init Buffer
    vgavideoInit()
    vgaclear()
    
    vga_putsl (A"[OK] Init() os")
    vga_putsl (A"[OK] Init() vgavideo")
    
    pci_keyboardInit() // USB || PS/2
    
    // IDT start
    idt_ripRemap()
    vga_puts(A"[OK] Remap() rip\n")
    idt_init()
    vga_puts(A"[OK] Init() idt\n")
    idt_start()
    vga_puts(A"[OK] Start() idt\n")
    
    int32 old
    int32 code
    int8  bcode
    int32 sstr = 0
    byte* str //= &sstr
    asm
    sub esp, 32
    mov [str], esp
    asm

    int32 i = 0
    loop
    {
        if IsKeyDown(VK.F)
            vga_putsl(A"VK.F is Down!")
        if IsKeyUp  (VK.H)
            vga_putsl(A"VK.H is Down!")
        if IsKeyPress(VK.G)
            vga_putsl(A"VK.G is Down!")
        if IsKeyDown(VK.Enter)
            vga_putsl(A"VK.ENTER is Down!")
        
        vga_cursorSet()
        if i % 100000 == 0 vga_puts(A"[+]")//vga_color.RED)
        , i = 0 
        i++
    }
}

inline defifTest1 ()
{
    defif testOs
    {
       int32 i = 0
       loop
       {
           if i == 1000 break
           if i % 100 == 0 vga_puts (A"[OS] buffer 100")
           vga_puts (A"[A]")
           vga_putsl (i)
           i++
       }
       vga_puts(-1232)
    }
}

struct _char_string { byte char byte zero }
// includes
include "idt.qs";
include "vgavideo.qs";
include "pcikeyboard.qs";
