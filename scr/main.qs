//using "proc32.inc"
using "struct.inc"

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
    //idt_setGates()
    
    // Init Buffer
    vgavideoInit()
    vgaclear()
    
    vga_putsl (A"[OK] Init os")
    vga_putsl (A"[OK] Init vgavideo")
    
    pci_keyboardInit() // USB || PS/2
    
    // IDT start
    idt_ripRemap()
    vga_putsl(A"[OK] Remap rip")
    idt_init()
    vga_putsl(A"[OK] Init idt")
    idt_start()
    vga_putsl(A"[OK] Start idt")
    
    qsr.SetPool(0x400000, 0x600000) // 4mb
    vga_putsl(A"[OK] Init Qscript runtime (QscriptNt)")
    
    vga_putsl(A"[OK] Start extra-shell")
    
    //int32 old
    //int32 code
    //int8  bcode
    //int32 sstr = 0
    //byte* str //= &sstr
    //asm
    //sub esp, 32
    //mov [str], esp
    //asm

    //int32 i = 0
    
    int32 inputpassword = 1111
    int32 savedpassword = 1111
    
    vga_putsc(A"extra-root ", vga_color.RED | vga_color.BRIGHT) vga_putsc(A"input password", vga_color.RED | vga_color.BLUE | vga_color.BRIGHT) vga_puts(A" : ") vga_newLine()
    
    if inputpassword != savedpassword loop {}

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
        if IsKeyDown(VK.NumPad8)
            vga_putsl(A"VK.NumPad8 is Down!")
        if IsKeyDown(VK.Right)
            vga_putsl(A"VK.RIGHT is Down!")
        if IsKeyDown(VK.Down)
            vga_putsl(A"VK.DOWN is Down!")
        if IsKeyDown(VK.Up)
            vga_putsl(A"VK.UP is Down!")
        
        //asm
        //push 'X'
        //call vga_put
        //add esp, 4
        //asm
        extraShellNextCommand()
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
include "qsrt\qsr.qh";
include "FunDebug.qs"
include "idt.qs";
include "extrashell.qs";
include "vgavideo.qs";
include "pcikeyboard.qs";

using section
{
asm
 times 65536 - ($ - $$) db 0
asm
}
