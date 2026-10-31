//=-------------=
// FunDebug
// Author: Qrell
//=-------------=

void FunDebug_dump(int32 index, int32 count, int32 endByte)
{
    int32 lowhex
    int32 highhex
    int32 temp
    loop ..endByte
    {
        asm
        mov eax, [index]
        mov edx, [qsr.Pool.PoolPtr]
        add edx, eax
        xor ecx, ecx
        mov cl, byte [edx]
        mov [temp], ecx
        asm

        lowhex = temp / 16
        highhex = temp - lowhex * 16
        
        if lowhex < 10 lowhex += 48 // 48
        else lowhex += 55
        if highhex < 10 highhex += 48
        else highhex += 55
                
                
        vga_puts (&lowhex)
        vga_puts (&highhex)
        vga_puts (A" ")
        
        if count == 16
        {
            vga_puts (A"    ")
            index -= count - 1
            loop ..count
            {
                asm
                mov eax, [index]
                mov edx, [qsr.Pool.PoolPtr]
                add edx, eax
                xor ecx, ecx
                mov cl, byte [edx]
                mov [temp], ecx
                asm
                if temp == 0 vga_puts (A".")
                else vga_puts(&temp)
                index++
            }
                vga_newLine()
                count = 0
        }
        index++
        count++
    }
}

byte* FunDebug_read(byte* str)
{
    byte* strChar = str
    int32 len
    int32 nextchar

    PCIKeyboardCode = 0
    loop {
        nextchar = pci_keyboardGetKey()

        if nextchar >= 65 && nextchar <= 90 && len < 64
        {
            //32
            if isHighCaps == 0
            {
                nextchar += 32
                asm
                mov ecx, [strChar]
                mov edx, [nextchar]
                mov byte [ecx], dl
                asm
            } else {
                asm
                mov ecx, [strChar]
                mov edx, [nextchar]
                mov byte [ecx], dl
                asm
            }
            
            PCIKeyboardCode = 0
            vga_put(nextchar)
            strChar++
            len++
        }
        
        if nextchar >= 48 && nextchar <= 58
        {
            PCIKeyboardCode = 0
            vga_put(nextchar)
            strChar++
            len++
        }
        
        if nextchar == VK.Back
        {
            if strChar != str
            {
                len--
                strChar--
                asm
                mov ecx, [strChar]
                mov edx, 0
                mov byte [ecx], dl
                asm
                videobuffer_x--
                videobuffer = videobufferStart + (videobuffer_y * videobufferX + videobuffer_x) * 2
                asm
                mov edx, [videobuffer]
                mov byte [edx], 0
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
                videobuffer = videobufferStart + (videobuffer_y * videobufferX + videobuffer_x) * 2
                
                if (videobuffer_y >= videobufferY)
                {
                    videobuffer_x = 0
                    videobuffer_y = -1
                    vgaclear()
                }
                vga_cursorSet()
                //vga_clear()
                PCIKeyboardCode = 0
            }
        }
        
        
        if nextchar == VK.Enter
        {
            vga_newLine()
            PCIKeyboardCode = 0
            return str
        }
    }
    return str
}

int32 FunDebugStr
int32 FunDebugBuffer

int32 FunDebug ()
{   
    if FunDebugStr == 0 
    FunDebugStr = malloc(512)
    if FunDebugBuffer == 0 
    FunDebugBuffer = malloc(512)
    
    byte* str = FunDebugStr//= malloc(1024)
    byte* buffer = FunDebugBuffer//= malloc(1024)

    vga_putsl (A"___ FunDebug Console ___") vga_putsl(A"___ str = salloc(512) : ") //vga_putsl (FunDebugStr)
    vga_putsl (A"___ buffer = salloc(512): ") //vga_putsl (FunDebugBuffer)
    
    int32 countByte
    int32 startByte
    int32 endByte
    
    int32 index
    int32 temp
    int32 count
    
    int32 lowhex
    int32 highhex

    loop {
        vga_puts (A"__ < ") str = FunDebug_read(str)
        if strif(str, A"help")
        {
            vga_putsl (A"Commands: ")
            vga_putsl (A" - heap_dump_from_end")
            vga_putsl (A" - heap_dump")
            vga_putsl (A" - heap_state") 
            vga_putsl (A" - heap")
            vga_putsl (A" - dump")
            vga_putsl (A" - readint32")
            vga_putsl (A" - readstring")
            vga_putsl (A" - writebyte")
            vga_putsl (A" - writeint32")
            vga_putsl (A" - callbuffer ?- for execute code")
            vga_putsl (A" - exit")
        }
        else-if strif(str, A"heap_state")
        {
            Console.endl()
            qsr.PoolPrint()
        }
        else-if strif(str, A"heap_dump")
        {
            vga_putsl (A" - startIndexOnHeap: ") str = FunDebug_read(str) startByte = ConvertStringToInt(str)
            vga_putsl (A" - countBytes: ") str = FunDebug_read(str) endByte = ConvertStringToInt(str)
            
            index = startByte
            count = 1
            FunDebug_dump(index, count, endByte)
        }
        else-if strif(str, A"heap_dump_from_end")
        {
            vga_putsl (A" - countByte: ") str = FunDebug_read(str) countByte = ConvertStringToInt(str)
          
            //startByte = qsr.Pool.PoolMaxSize - countByte
            asm
            mov edx, [qsr.Pool.PoolMaxSize]
            mov ecx, [countByte]
            sub edx, ecx
            mov [startByte], edx
            asm
            
            index = startByte
            count = 1
            FunDebug_dump(index, count, countByte)
        }
        else-if strif(str, A"heap")
        {
            PoolHeader* block
            
            asm
            mov eax, [firstPoolHeader]
            mov [block], eax
            asm
            
            loop {
                vga_putsl (A"=== FreeBlock ===\n| size: ")
                vga_putsl (block.size) printq @string (A"\n| next: ")
                vga_putsl (block.next) printq @string (A"\n| back: ")
                vga_putsl (block.back)
                vga_putsl (A"=================\n\n - ") vga_puts(index) vga_puts (A" + ")
                vga_putsl (A" or exit\n < ") 
                
                str = FunDebug_read(str)
                if strif(str, A"-")
                    index--,
                    block = block.back
                if strif(str, A"+")
                    index++,
                    block = block.next
                if strif(str, A"exit")
                    break
            }
            
        }
        else-if strif(str, A"dump")
        {
            vga_putsl (A" - startAddress: ") str = FunDebug_read(str) startByte = ConvertStringToInt(str)
            vga_putsl (A" - countBytes: ") str = FunDebug_read(str) endByte = ConvertStringToInt(str)
            
            index = startByte
            count = 1
            loop ..endByte
            {
                asm
                mov edx, [index]
                xor ecx, ecx
                mov cl, byte [edx]
                mov [temp], ecx
                asm
                
                lowhex = temp / 16
                highhex = temp - lowhex * 16
                
                if lowhex < 10 lowhex += 48 // 48
                else lowhex += 55
                if highhex < 10 highhex += 48
                else highhex += 55

                
                vga_puts (&lowhex)
                vga_puts (&highhex)
                vga_puts (A" ")
                
                if count == 16
                {
                    vga_puts (A"    ")
                    index -= count - 1
                    loop ..count
                    {
                        asm
                        mov edx, [index]
                        xor ecx, ecx
                        mov cl, byte [edx]
                        mov [temp], ecx
                        asm
                        if temp == 0 vga_puts (A".")
                        else vga_puts(&temp)
                        index++
                    }
                    index--
                    vga_newLine()
                    count = 0
                }
                index++
                count++
            }
        }
        else-if strif(str, A"readint32")
        {
            vga_putsl (A" - Address: ") str = FunDebug_read(str)
            startByte = ConvertStringToInt(str)
            
            asm
            mov ecx, [startByte]
            mov edx, [ecx]
            mov [startByte], edx
            asm
            vga_putsl (A" - Value: ")
            vga_putsl (startByte)
        }
        else-if strif(str, A"writebyte")
        {
            vga_putsl (A" - Address: ") str = FunDebug_read(str)
            startByte = ConvertStringToInt(str)
            vga_putsl (A" - Value: ") str = FunDebug_read(str)
            endByte = ConvertStringToInt(str)
            
            asm
            mov ecx, [startByte]
            mov edx, [endByte]
            mov byte [ecx], dl
            asm
        }
        else-if strif(str, A"writeint32")
        {
            vga_putsl (A"\n - Address: ") str = FunDebug_read(str)
            startByte = ConvertStringToInt(str)
            vga_putsl (A"\n - Value: ") str = FunDebug_read(str)
            endByte = ConvertStringToInt(str)
            
            asm
            mov ecx, [startByte]
            mov edx, [endByte]
            mov dword [ecx], edx
            asm
        }
        else-if strif(str, A"callbuffer")
        {
            asm
            call [buffer]
            mov [temp], eax
            asm
            vga_putsl (A" - EAX: ") printq @int32(temp)
        }
        else-if strif(str, A"call")
        {
            vga_putsl (A" - Address: ") str = FunDebug_read(str)
            temp = ConvertStringToInt(str)
            asm
            call [temp]
            mov [temp], eax
            asm
            vga_putsl (A" - EAX: ") vga_putsl(temp)
        }
        else-if strif(str, A"readstring")
        {
            vga_putsl (A" - Address: ") str = FunDebug_read(str)
            startByte = ConvertStringToInt(str)
            
            asm
            mov ecx, [startByte]
            mov [startByte], ecx
            asm
            vga_putsl (A" - Value: ")
            vga_putsl (startByte)
        }
        else-if strif(str, A"exit")
        {
            mfree(str)
            return 0
        }
    }
    return 0
}
