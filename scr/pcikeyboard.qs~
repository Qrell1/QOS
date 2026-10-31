include "keyboard.qh"

const ClassCode = 0x0C 
const Subclass  = 0x03 
const ProgIF    = 0x30

//val32 = 0x80000000 | (bus << 16) | (slot << 11) | (function << 8) | (offset & 0xFC)

const PCIConfigAddress = 0xCF8
const PCIOutAddress    = 0xCFC

struct PCIDivaceSignature
{
    int32 ClassCode
    int32 Subclass
    int32 ProgIF
    int32 RevisionID
}


int32 PCIKeyboardOldKey
int32 PCIKeyboardCode
int32 PCIKeyboardTemp
int32 PCIKeyboardExtraCode

void pci_keyboardInit()
{
    asm
    mov al, 0x20
    out 0x64, al
.wait_read:
    in al, 0x64
    test al, 1
    jz .wait_read
    in al, 0x60
    mov bl, al

    or bl, 0x01

    and bl, 0xEF

    mov al, 0x60
    out 0x64, al
.wait_write:
    in al, 0x64
    test al, 2
    jnz .wait_write
    mov al, bl
    out 0x60, al
    asm
    // bus 0-255
    // slot 0-31
    // function 0-7
    /*
    int32 bus = 0
    int32 slot = 0
    int32 function = 0
    int32 offset = 0x08
    
    PCIDivaceSignature signature?
    signature.ClassCode = 0
    signature.Subclass = 0
    signature.ProgIF = 0
    signature.RevisionID = 0
    
    int32 flag = 0
    int32 puts
    
    loop
    {
        slot = 0
        loop 
        {
            function = 0
            loop
            {
                int32 val32 = 0x80000000 | (bus << 16) | (slot << 11) | (function << 8) | (offset & 0xFC)
                //vga_putsl(val32)
                asm
                mov eax, [val32]
                mov dx, 0xCF8
                out dx, eax
                mov dx, 0xCFC
                in eax, dx // [CLASS][SUBCLASS][PROGIF][REVISIONID]
                mov [puts], eax
                mov ebx, eax
                shr ebx, 24
                mov byte [signature.ClassCode], bl
                mov ebx, eax
                shr ebx, 16
                mov byte [signature.Subclass], bl
                mov ebx, eax
                shr ebx, 8
                mov byte [signature.ProgIF], bl
                mov ebx, eax
                mov byte [signature.RevisionID], bl
                asm
                if signature.ClassCode == ClassCode && signature.Subclass == Subclass && signature.ProgIF == ProgIF
                    flag = 1, break
                function++
                if function == 7 break
            }
            slot++
            if slot == 31 || flag break
        }
        bus++
        if bus == 255 || flag break
    }
    */
    //if flag == 1 return void // USB
    //else // PS/2
    //{
        pci_keyboardIntInit()
        vga_putsl(A"[OK] Init() ps/2 drive")
    //}
}

int32 pci_keyboardGetVkKey(int32 code)
{
    if PCIKeyboardExtraCode == 2
    { 
        //vga_putsl(PCIKeyboardCode & 0x7F)// vga_puts(A" | ") vga_puts(PCIKeyboardCode)
        asm
        mov ecx, [code]
        mov al, [vk$2table + ecx]
        movzx eax, al
        mov [code], eax
        asm
        //PCIKeyboardExtraCode = 0
        //vga_putsl(code)
        return code
    }
    if PCIKeyboardExtraCode == 1
    {
        PCIKeyboardExtraCode = 2
        return 0
    }
    asm
    mov ecx, [code]
    mov al, [vk$table + ecx]
    movzx eax, al
    mov [code], eax
    asm
    return code
}

int32 pci_keyboardGetKey()
{
    //if PCIKeyboardTemp & 1 == 1 
    //{
        if (PCIKeyboardCode & 0x80) PCIKeyboardCode = 0, return 0
        int32 temp = pci_keyboardGetVkKey(PCIKeyboardCode & 0x7F)
        //PCIKeyboardCode = 0
        return temp
        //if (pci_keyboardGetVkKey(PCIKeyboardCode & 0x7F) != 0) return PCIKeyboardCode
        //PCIKeyboardCode = 0 return pci_keyboardGetVkKey(PCIKeyboardCode & 0x7F)
    //}
}

int32 pci_keyboardGetKey(VK key)
{
    //if PCIKeyboardTemp & 1 == 1 
    //{
        if pci_keyboardGetVkKey(PCIKeyboardCode & 0x7F) == key 
        {
            if PCIKeyboardCode & 0x80 PCIKeyboardCode = 0, return 2
            PCIKeyboardCode = 0  return 1
        }
    //}
    return 0
}

void pci_keyboardIntInit()
{//(int32 num, int32 handler, int16 sel, byte flags)
    idt_setGate(0x21, &()pci_keyboardUpdate, 0x08, 0x8E)
    
}

interruption pci_keyboardUpdate()
{
    asm
    in al, 0x64
    movzx eax, al 
    //mov [PCIKeyboardTemp], eax
    asm
    
    //vga_puts(A"IRQ1")
    
    if PCIKeyboardExtraCode == 2
       PCIKeyboardExtraCode = 0
    
    if PCIKeyboardExtraCode > 0
    {
        asm
        mov dx, 0x60
        in al, dx
        movzx ebx, al
        mov [PCIKeyboardCode], ebx
        asm
        PCIKeyboardExtraCode = 2
    }
    else//-if PCIKeyboardTemp & 1 == 1 
    {
        asm
        mov dx, 0x60
        in al, dx
        movzx ebx, al
        mov [PCIKeyboardCode], ebx
        cmp al, 0xE0
        jne .false
        mov byte [PCIKeyboardCode], 0
        mov [PCIKeyboardExtraCode], 1
        .false:
        asm
    }
}

using section
{
asm
    align 4
 vk$table:
    db 0x00
    db 0x1B          //Escape
    db 0x31, 0x32    //Key1, Key2
    db 0x33, 0x34    //Key3, Key4
    db 0x35, 0x36    //Key5, Key6
    db 0x37, 0x38    //Key7, Key8
    db 0x39          //Key9
    db 0x30          //Key0
    db 0xBA, 0xBB    //OemSemicolon, OemPlus
    db 0x08          //Back
    db 0x09          //Tab
    db 0x51, 0x57    //Q, W
    db 0x45, 0x52    //E, R
    db 0x54, 0x59    //T, Y
    db 0x55, 0x49    //U, I
    db 0x4F, 0x50    //O, P
    db 0xDB, 0xDD    //OemOpenBrackets, OemCloseBrackets
    db 0x0D          //Return
    db 0xA2          //LControl
    db 0x41, 0x53    //A, S
    db 0x44, 0x46    //D, F
    db 0x47, 0x48    //G, H
    db 0x4A, 0x4B    //J, K
    db 0x4C, 0xBA    //L, OemSemicolon
    db 0xDE, 0xC0    //OemQuotes, OemTilde
    db 0xA0          //LShift
    db 0xDC          //OemPipe
    db 0x5A, 0x58    //Z, X
    db 0x43, 0x56    //C, V
    db 0x42, 0x4E    //B, N
    db 0x4D, 0xBC    //M, OemComma
    db 0xBE, 0xBF    //OemPeriod, OemQuestion
    db 0xA1          //RShift
    db 0x6A          //Multiply
    db 0xA4          //LMenu
    db 0x20          //Space
    db 0x14          //Caps Lock
    db 0x70, 0x71    //F1, F2
    db 0x72, 0x73    //F3, F4
    db 0x74, 0x75    //F5, F6
    db 0x76, 0x77    //F7, F8
    db 0x78, 0x79    //F9, F10
    db 0x90          //NumLock
    db 0x91          //Scroll
    db 0x67, 0x68//72    //NumPad7, NumPad8
    db 0x69, 0x6D    //NumPad9, Subtract
    db 0x64, 0x65    //NumPad4, NumPad5
    db 0x66, 0x6B    //NumPad6, Add
    db 0x61, 0x62//80    //NumPad1, NumPad2
    db 0x63, 0x60    //NumPad3, NumPad0
    db 0x6E          //Decimal
    db 0x00, 0x00    //
    db 0x00          //
    db 0x7A, 0x7B    //F11, F12
 vk$2table:
    times 0x10 db 0             // 00-0F
    db 0xB1                     // 10 MediaPrevTrack
    times 0x08 db 0             // 11-18
    db 0xB0                     // 19 MediaNextTrack
    times 0x02 db 0             // 1A-1B
    db 0x0D                     // 1C NumPad Enter
    db 0xA3                     // 1D RControl
    times 0x02 db 0             // 1E-1F
    db 0xAD                     // 20 VolumeMute
    db 0xB7                     // 21 LaunchApp2
    db 0xB3                     // 22 MediaPlayPause
    times 0x01 db 0             // 23
    db 0xB2                     // 24 MediaStop
    times 0x09 db 0             // 25-2D
    db 0xAE                     // 2E VolumeDown
    times 0x01 db 0             // 2F
    db 0xAF                     // 30 VolumeUp
    times 0x01 db 0             // 31
    db 0xAC                     // 32 BrowserHome
    times 0x02 db 0             // 33-34
    db 0x6F                     // 35 Divide
    times 0x01 db 0             // 36
    db 0x2C                     // 37 PrintScreen
    db 0xA5                     // 38 RMenu
    times 0x0D db 0             // 39-45
    db 0x03                     // 46 Cancel
    db 0x24                     // 47 Home
    db 0x26                     // 48 Up
    db 0x21                     // 49 Prior (PageUp)
    db 0x6D                     // 4A Subtract
    db 0x25                     // 4B Left
    db 0x0C                     // 4C Clear
    db 0x27                     // 4D Right
    db 0x6B                     // 4E Add
    db 0x23                     // 4F End
    db 0x28                     // 50 Down
    db 0x22                     // 51 Next (PageDown)
    db 0x2D                     // 52 Insert
    db 0x2E                     // 53 Delete
    db 0x2C                     // 54 Snapshot
    times 0x01 db 0             // 55
    db 0x2F                     // 56 Help
    db 0x70                     // 57 F1
    db 0x71                     // 58 F2
    db 0x72                     // 59 F3
    db 0x73                     // 5A F4
    db 0x74                     // 5B F5
    db 0x75                     // 5C F6
    db 0x76                     // 5D F7
    db 0x77                     // 5E F8
    db 0x78                     // 5F F9
    db 0x79                     // 60 F10
    db 0x7A                     // 61 F11
    db 0x7B                     // 62 F12
    db 0x7C                     // 63 F13
    db 0x7D                     // 64 F14
    db 0x7E                     // 65 F15
    db 0x7F                     // 66 F16
    db 0x80                     // 67 F17
    db 0x81                     // 68 F18
    db 0x82                     // 69 F19
    db 0x83                     // 6A F20
    db 0x84                     // 6B F21
    db 0x85                     // 6C F22
    db 0x86                     // 6D F23
    db 0x87                     // 6E F24
    times 0x91 db 0             // 6F-FF
asm
}
