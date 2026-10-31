


enum ETT {
    NULL, STRING, WORD, NUMBER, TS, PS, LK, RK, OPER, SPACE, OTHER, COMMENT,
    GLYPHS, NUMS
}

struct EToken
{
    ETT type
    byte* value
}


int32 ELexCharOnly (byte* str) // TS4   PS5  LK6 RK7 OP8 SPACE9 OTHER10
{   
    //int32 istr
    asm
    xor eax, eax
    mov ecx, [str]
    mov al, byte [ecx]
    
    mov ebx, eax
    //mov [istr], eax
    asm

    $istr2// = istr
    // TS4
    if istr2 == 0x2E
        return 4
    // PS5
    if istr2 == 0x2C
        return 5
    // LK6
    if istr2 == 0x28
        return 6
    // RK7
    if istr2 == 0x29
        return 7
    // SPACE9
    if istr2 == 0x20
        return 9
    // COMMENT11
    if istr2 == 59
        return 11
    // STRING1
    if istr2 == 34
        return 1
    // NUMBER3 [48|49|50|51|52|53|54|55|56|57] [0|1|2|3|4|5|6|7|8|9]
    if istr2 >= 48 && istr2 <= 57
        return 3
    
    if istr2 == 9
        return 9
    if istr2 == 10
        return 9
    if istr2 == 20
        return 9
    if istr2 == 13
        return 9
    
    // OP8
    if istr2 == 0x3D return 8
    if istr2 == 0x3C return 8
    if istr2 == 0x3E return 8
    if istr2 == 0x21 return 8
    if istr2 == 0x2D return 8
    if istr2 == 0x2B return 8
    if istr2 == 0x2A return 8
    if istr2 == 0x2F return 8
    if istr2 == 0x3A return 8
    if istr2 == 0x26 return 8
    if istr2 == 0x7C return 8 

    return 2
}

const Lencoding_size = 1
const Lbit_offset = 4
List @EToken ELexing (byte* data, HeapFiber* fiber)
{
    int32 len = extraShellLen(data)

    int32 f
    int32 flag
    int32 index
    int32 memorystrchar
    byte* strchar = &memorystrchar
    
    int8* ctemp 
    int32  ptrtemp
    
    int32 oic
    int32 offset
    int32 old
    
    HeapFiber* gline = fiber
    
    offset = gline.endPtr
    old    = gline.endPtr
    
    EToken token?
    List @EToken tokens?
    
    loop
    {
        //---==-+-==---//
        if index >= len break
        
        oic = index + data
        asm
        xor eax, eax
        mov ecx, [oic]
        mov al, byte [ecx]
        mov ecx, [strchar]
        mov byte [ecx], al
        asm
        
        whilestart:
        if flag == 0 
        {
            f = ELexCharOnly(strchar) // TS4   PS5  LK6 RK7 OP8 SPACE9 OTHER10
            
            if f == 11 // COMMENT
                flag = 4, ptrtemp = offset,
                jump whilebye
            if f == 1  // STRING
                flag = 3, ptrtemp = offset, 
                jump whilebye
            if f == 3  // NUMBER
                flag = 2, ptrtemp = offset,
                jump whilestart
            if f == 2  // WORD
                flag = 1, ptrtemp = offset,
                jump whilestart
            if f == 8 // OPER
                flag = 5, ptrtemp = offset,
                asm
                mov esi, [strchar]
                mov eax, [esi]
                mov ecx, [ptrtemp]
                mov [ecx], eax
                asm
                ,offset += Lencoding_size,
                jump whilebye

            if f != ETT.SPACE
            {
                token.type = f
                string* v = offset
                offset += Lbit_offset
                asm
                mov esi, [strchar]
                mov eax, [esi]
                mov ecx, [v]
                mov [ecx], eax
                asm
                token.value = v
                tokens.add(token)
            }
            
            jump whilebye
        }
        if flag == 1 // word
        {
            f = ELexCharOnly(strchar)
            string* i = offset

            if f == 2
            {
                asm
                xor eax, eax
                mov ecx, [strchar]
                mov ax, word [ecx]
                mov ecx, [offset]
                mov word [ecx], ax
                asm
                offset += Lencoding_size
                jump whilebye
            } else {
                offset += offset % 4 + 4//(offset - ptrtemp) % Lbit_offset + Lbit_offset
                flag = 0
                
                token.type = ETT.WORD
                token.value = ptrtemp
                tokens.add(token)

                jump whilestart
            }
        }
        if flag == 2 // number
        {
            f = ELexCharOnly(strchar)
            if f == 3
            {
                asm
                xor eax, eax
                mov ecx, [strchar]
                mov ax, word [ecx]
                mov ecx, [offset]
                mov word [ecx], ax
                asm
                offset += Lencoding_size
                jump whilebye
            } else {
                offset += offset % 4 + 4//(offset - ptrtemp) % Lbit_offset + Lbit_offset
                flag = 0
                
                token.type = ETT.NUMBER
                token.value = ptrtemp
                tokens.add(token)
                
                jump whilestart
            }
            jump whilebye
        }
        if flag == 3 // string
        {
            f = ELexCharOnly(strchar)
            if f != 1
            {
                asm
                xor eax, eax
                mov ecx, [strchar]
                mov ax, word [ecx]
                mov ecx, [offset]
                mov word [ecx], ax
                asm
                offset += Lencoding_size
                jump whilebye
            } else {
                offset += offset % 4 + 4//(offset - ptrtemp) % Lbit_offset + Lbit_offset
                flag = 0
                
                token.type = ETT.STRING
                token.value = ptrtemp
                tokens.add(token)
                
                jump whilebye
            }
        }
        if flag == 4 // comment
        {
            f = ELexCharOnly(strchar)
            if f != 11
            {
                offset += Lencoding_size
                jump whilebye
            } else {
                offset += offset % 4 + 4//(offset - ptrtemp) % Lbit_offset + Lbit_offset
                flag = 0
                
                jump whilebye
            }
        }
        if flag == 5 // oper
        {
            f = ELexCharOnly(strchar)
            if f == 8
            {
                asm
                xor eax, eax
                mov ecx, [strchar]
                mov ax, word [ecx]
                mov ecx, [offset]
                mov word [ecx], ax
                asm
                offset += Lencoding_size
                flag = 0
                
                token.type = ETT.OPER
                token.value = ptrtemp
                tokens.add(token)
                
                offset += offset % 4 + 4//(offset - ptrtemp) % Lbit_offset + Lbit_offset
                jump whilebye
            } else {
                offset += offset % 4 + 4//(offset - ptrtemp) % Lbit_offset + Lbit_offset
                flag = 0
                
                token.type = ETT.OPER
                token.value = ptrtemp
                tokens.add(token)
                
                jump whilebye
            }
        }
        
        whilebye:
        index++
    }
    
    return tokens
}

int32 extraShellLen (byte* str)
{
	asm
    push edi
	mov edi, [str]
    xor ebx, ebx;
    .next_iter:;
        mov eax, ebx
        cmp byte [edi + eax], 0;
        je .close;
        inc ebx;
        jmp .next_iter;
    .close:;
    pop edi
    asm
    int32 resualt
    asm
        mov [resualt], ebx
    asm
    return resualt
}

int32 extraShellStrif(byte* str1, byte* str2)
{
    int32 str1Len = extraShellLen(str1)
    int32 str2Len = extraShellLen(str2)
    
    if (str1Len != str2Len) return 0
    else {
        asm
        mov edi, [str1]
        mov esi, [str2]
        asm
        enumerator int32 index, str1Len
        {
            asm
            mov eax, [index]
            mov dl, byte [esi + eax]
            cmp byte [edi + eax], dl
            jne .strif.closeFalse
            cmp byte [edi + eax], 0
            je .strif.close
            asm
        }
        .strif.close:
        return 1
        .strif.closeFalse:
        return 0
    }
}

int32 isHighCaps
int32 writeBuffer

List @EToken etokens?
void extraShellNextCommand ()
{
    int32 nextchar
    byte* writeChar
    int32 temp
    int32 len
    int32 sd
    isHighCaps = 0
    
    asm
    sub esp, 64
    mov [writeBuffer], esp
    xor eax, eax
    .iter0:
    mov esi, [writeBuffer]
    add esi, eax
    mov byte [esi], 0
    inc eax
    cmp eax, 64
    jne .iter0
    asm
    writeChar = writeBuffer
    
    vga_putsc(A"extra-root@", vga_color.RED | vga_color.BRIGHT) vga_putsc(A"qrell", vga_color.RED | vga_color.BLUE | vga_color.BRIGHT) vga_puts(A" < ")
    
    loop
    {
        nextchar = pci_keyboardGetKey()
        //vga_puts(A"Next ") vga_putsl(nextchar)
        
        //if sd % 1000000 == 0 vga_puts(A"[+]"), vga_puts(nextchar), sd = 0
        //sd++
        if nextchar >= 65 && nextchar <= 90 && len < 64
        {
            //32
            if isHighCaps == 0
            {
                nextchar += 32
                asm
                mov ecx, [writeChar]
                mov edx, [nextchar]
                mov byte [ecx], dl
                asm
            } else {
                asm
                mov ecx, [writeChar]
                mov edx, [nextchar]
                mov byte [ecx], dl
                asm
            }
            
            PCIKeyboardCode = 0
            vga_put(nextchar)
            writeChar++
            len++
        }
        
        if nextchar == VK.Capital
        {
            PCIKeyboardCode = 0
            if isHighCaps == 1
            {
                isHighCaps = 0
            } else isHighCaps = 1
        }
        

        if nextchar == VK.Enter
        {
            /*
            vga_puts(A"VK.Enter")
            PCIKeyboardCode = 0
            int32 sizecode = qsr.len_string(writeChar) * 4
 
            HeapFiber generalFiber?
            generalFiber.init(sizecode)

            EToken token?
            etokens = ELexing(writeBuffer, generalFiber)
            int32 type = etokens.Count
            
            enumerator int32 i, etokens.Count
            {
                
                vga_puts (A"LType: ") vga_puts (token.type)
                vga_puts (A" | Value: ") vga_puts (token.value)
            }*/
            vga_newLine()
            if len == 8 && extraShellStrif(writeBuffer, A"fundebug")
            {
                vga_putsl(A" > fundebug start...")
                FunDebug()
            }
            else-if len == 4 && extraShellStrif(writeBuffer, A"help")
            {
                vga_putsl(A" > commands: help, clear, reboot")
                vga_putsl(A" >  about, echo")
            }
            else-if len == 5 && extraShellStrif(writeBuffer, A"about")
            {
                vga_putsl(A" > QOS v0.1")
                vga_putsl(A" > Kernel: QScript")
                vga_putsl(A" > Author: Qrell")
            }
            else-if len == 5 && extraShellStrif(writeBuffer, A"clear")
            {
                vgaclear()
            } 
            else-if len == 6 && extraShellStrif(writeBuffer, A"reboot")
            {
                vga_putsl(A" rebooting...")
            } else
                vga_putsl(A" unknow command!")
            
            asm
            xor eax, eax
            .iter:
            mov esi, [writeBuffer]
            add esi, eax
            mov byte [esi], 0
            inc eax
            cmp eax, 64
            jne .iter
            asm
            
            asm
            add esp, 64
            asm
            return void
        }
        
        if nextchar == VK.Back
        {
            //vga_puts(A"VK.Back is Down!")
            if writeChar != writeBuffer
            {
                len--
                writeChar--
                asm
                mov ecx, [writeChar]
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
        
        if nextchar >= 48 && nextchar <= 58
        {
            PCIKeyboardCode = 0
            vga_put(nextchar)
            writeChar++
            len++
        }
    }
}
