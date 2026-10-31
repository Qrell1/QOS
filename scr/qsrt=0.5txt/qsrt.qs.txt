defif TPLATFORM == PWIN using "../qsrt/lib/win32w.inc";

Qsr qsr?;

struct PoolHeader
{
    int32 size
    PoolHeader* next
    PoolHeader* back
}

PoolHeader* firstPoolHeader
PoolHeader* lastPoolHeader


// Сам рантайм
void qsr_len_string ()
{
	asm
	push edi;
    xor ebx, ebx;
    .next_iter:;
        mov eax, ebx
        imul eax, 2
        cmp word [edi + eax], 0;
        je .close;
        inc ebx;
        jmp .next_iter;
    .close:;
        pop edi;
	asm
}
void qsr_uint_to_str()
{
	asm
	push ebx;
    push ecx;
    push edx;
    //mov edi, qsr.Console.ConsoleBuffer + 22;
    mov edi, [qsr.Console.ConsoleBuffer]
    add edi, 44
    mov word [edi], 0;
    sub edi, 2;
    mov ebx, 10;
    test eax, eax;
    jnz .convert;
    mov word [edi], '0';
    jmp .done;
.convert:;
    xor edx, edx;
    div ebx;
    add dl, '0';
    mov [edi], dl;
    mov byte [edi+1], 0;
    sub edi, 2;
    test eax, eax;
    jnz .convert;
.done:;
    add edi, 2;
    pop edx;
    pop ecx;
    pop ebx;
	asm
}

// << Консольное Внутре рантаймовое >>
//Процедуры
void qsr.p_printf (string* message)
{
    asm
    push ebx;
    mov edi, [message];
    call qsr_len_string;
    push 0;
    push [qsr.Console.ConsoleBuffer];
    push ebx;
    push edi;
    push [qsr.Console.ConsoleHandle];
    asm
    defif TPLATFORM == PWIN
	    asm
        call [WriteConsoleW];
        pop ebx;
	    asm
    defif TPLATFORM == PQOS
        asm
        call WriteConsoleW;
        pop ebx;
	    asm
}
//Макросы

void qsr.printva (string* message)
{
    asm
	push ebx;
    push eax;
    mov eax, [message];
    call qsr_uint_to_str;
    call qsr_len_string;
    push 0;
    push [qsr.Console.ConsoleBuffer];
    push ebx;
    push edi;
    push [qsr.Console.ConsoleHandle];
    asm
    defif TPLATFORM == PWIN
        asm
        call [WriteConsoleW];
        pop eax;
        pop ebx;
	    asm
    defif TPLATFORM == PQOS
        asm
        call WriteConsoleW;
        pop eax;
        pop ebx;
	    asm
}
//Функции
int32 qsr.getTick ()
{
	int32 resualt
    resualt = GetTickCount()
	return resualt
}

int32 malloc (int32 size)
{
	/// * Что мы здесь должны сделать
	//  * Сохранение Pool End для указателя на выделеную память +4 от заголовка
	//  * А потом Изменить методанные Pool
	/// *
	size += (size % 4) + 8 // Ну первым шагом нужно добавить размер заголовка
    
    PoolHeader* block = firstPoolHeader
    
    if (qsr.Pool.PoolMaxSize - qsr.Pool.PoolTotalSize < size) return 0 
    enumerator int32 i, qsr.Pool.PoolItemCount
    {
        if block.size == size
        {
            @pop eax@ // Чтобы не забивать стек счётчиком цикла
            
            block.back.next = block.next
            block.next.back = block.back
       
            asm
            mov edx, [block]
            lea ebx, [edx + PoolHeader.next]
            mov dword [ebx], 0 
            lea ebx, [edx + PoolHeader.back]
            mov dword [ebx], 0
            asm
            qsr.Pool.PoolItemCount++
            qsr.Pool.PoolFreeBlocks--
            qsr.Pool.PoolTotalSize += size
            return block + 4 // смещение от size
        }
        if block.size > size
        {
            @pop eax@
            PoolHeader* offset = block + block.size - size
            
            offset.size = size
            block.size -= size
            
            qsr.Pool.PoolItemCount++
            qsr.Pool.PoolTotalSize += size
            return offset + 4
        }

        if block.next == 0 break
        block = block.next
    }
    
    printq @string ("Error Pool Fragmentation!")
    return 0
}
void mfree (int32 ptr)
{
	/// * Что мы здесь должны сделать
	//  * Удалить всё указатели на Блок Памяти
	//  * Изменить методанные Пулла
	/// *
	PoolHeader* block = ptr - 4
    int32 size = block.size

    
    PoolHeader* next = firstPoolHeader
    PoolHeader* back
    int32 flag
    
    enumerator int32 i, qsr.Pool.PoolFreeBlocks
    {
        if next > block
        {
            block.next = next
            block.back = next.back
            if next.back != 0
                next.back.next = block
            next.back = block
            flag = 1
            break
        }
        
        if next.next == 0 break
        next = next.next
    }

    if flag == 0 ..4
        next = lastPoolHeader
        next.next = block
        block.back = next
        lastPoolHeader = block
     

    back = block.back
    next = block.next
    
    if back != 0 && block - back.size == block
    {      
        back.size += block.size
        back.next = block.next
        
        asm
        mov edx, [block]
        lea ebx, [edx + PoolHeader.size]
        mov dword [ebx], 0
        add ebx, 4
        mov dword [ebx], 0 
        add ebx, 4
        mov dword [ebx], 0
        asm
        
        block = back
        qsr.Pool.PoolFreeBlocks--
    }
    
    if next != 0 && next - block.size == block
    {
        block.size += next.size
        block.next = next.next
        
        asm
        mov edx, [next]
        lea ebx, [edx + PoolHeader.size]
        mov dword [ebx], 0
        add ebx, 4
        mov dword [ebx], 0 
        add ebx, 4
        mov dword [ebx], 0
        asm
        qsr.Pool.PoolFreeBlocks--
    }
    
    qsr.Pool.PoolFreeBlocks++
    qsr.Pool.PoolItemCount--
    qsr.Pool.PoolTotalSize -= size
}
void mcopy (int32 ptr, int32 ptrto, int32 size)
{
	asm
	mov esi, [ptr]
	mov edi, [ptrto]
	mov ecx, [size]
	shr ecx, 2
    rep movsd
	asm
}
void qsr.exit(int32 errorCode)
{
    defif TPLATFORM == PWIN
	    asm
	    mov eax, [errorCode]
	    call [ExitProcess]
	    asm
    defif TPLATFORM == PQOS
        asm
	    mov eax, [errorCode]
	    call ExitProcess
	    asm
}
// << ----------------------------- >>

// Консольно Используемое
inline Console.getch () //invoke ReadConsoleA, [qsr.Console.ConsoleHandle], qsr.Console.ConsoleCharBuffer, 1, qsr.Console.ConsoleBytesRead, 0;
{
    defif TPLATFORM == PWIN
	    asm
	    call [_getch];
	    asm
	//_getch()
}
inline Console.endl ()
{
    asm
    push ebx;
    push 0;
    push [qsr.Console.ConsoleBuffer];
    push 2;
    push endl;
    push [qsr.Console.ConsoleHandle];
    asm
    defif TPLATFORM == PWIN
	    asm
        call [WriteConsoleW];
        pop ebx;
	    asm
    defif TPLATFORM == PQOS
        asm
        call WriteConsoleW;
        pop ebx;
	    asm
}
inline Console.cin (int32 var)
{
	asm
	//lea eax, [var];
	//push eax;
	//push varFormat;
	//call [scanf];
	//add esp, 8;
	asm
}

// Инициализация рантайма
inline qsr.GetConsoleHandle()
{
    GetStdHandle(STD_OUTPUT_HANDLE)
	asm
    //invoke GetStdHandle, STD_OUTPUT_HANDLE;
    mov [qsr.Console.ConsoleHandle], eax;
    xor eax, eax;
	asm
}
inline qsr.GetHeapHandle()
{
    qsr.qsrHeap.Handle = GetProcessHeap()
	asm
	//invoke GetProcessHeap
	//mov [qsr.qsrHeap.Handle], eax
	//test eax, eax
	//mov eax, 1
	//jz Error
	xor eax, eax
    asm
}

inline qsr.AllocPool(int32 poolSize)
{
	asm
    push dword [qsr.AllocPool0]
	push dword HEAP_ZERO_MEMORY
	push dword [qsr.qsrHeap.Handle]
    asm
	
    defif TPLATFORM == PWIN
        asm
        call [HeapAlloc]
        asm
    defif TPLATFORM == PQOS
        asm
        call HeapAlloc
        asm
    
    asm
	//test eax, eax
	//mov eax, 2
    //jz Error
	mov [qsr.Pool.PoolPtr], eax
	mov ecx, [qsr.AllocPool0]
	mov [qsr.Pool.PoolMaxSize], ecx
	mov [qsr.Pool.PoolEnd], eax
    mov [eax], ecx
    mov [firstPoolHeader], eax
    mov [lastPoolHeader], eax
    inc [qsr.Pool.PoolItemCount]
    inc [qsr.Pool.PoolFreeBlocks]
    asm
}

void qsr.SetPool(int32 startIndex, int32 endIndex)
{
    int32 size = endIndex - startIndex
    asm
	mov eax, [startIndex]
	mov [qsr.Pool.PoolPtr], eax
	mov ecx, [size]
	mov [qsr.Pool.PoolMaxSize], ecx
	mov [qsr.Pool.PoolEnd], eax
    mov [eax], ecx
    mov [firstPoolHeader], eax
    mov [lastPoolHeader], eax
    inc [qsr.Pool.PoolItemCount]
    inc [qsr.Pool.PoolFreeBlocks]
    asm
    //vga_puts(A"-------")
}

void qsr.init(int32 poolSize)
{
	qsr.GetConsoleHandle();

    // Alloc Pool
	qsr.GetHeapHandle();
	qsr.AllocPool(poolSize);

    asm
    lea eax, [char_buffer]
    mov [qsr.Console.ConsoleCharBuffer], eax
    mov [qsr.Console.ConsoleBuffer], eax
    asm
    //qsr.printfl("<<< QscriptNt Console >>");
}

struct heap
{
	int32 Handle;
	int32 Error;
}

struct poolFrame
{
	int32 PoolPtr;
	int32 PoolMaxSize;
	int32 PoolTotalSize;
	int32 PoolEnd;
	int32 PoolItemCount;
    int32 PoolFreeBlocks;
}

struct console {
	int32 ConsoleHandle;
	int32 ConsoleBuffer;
	//int32 ConsoleTempPtr;
	int32 ConsoleCharBuffer;
	int16 ConsoleChar;
	int32 ConsoleBytesRead;
}

struct Qsr {
	console Console;
	poolFrame Pool;
	heap qsrHeap;
}

const STD_OUTPUT_HANDLE = -11
const STD_INPUT_HANDLE = -10
const HEAP_ZERO_MEMORY = 8

// data

//defif BASESTRING == BSTRINGW
using section {
asm
	endl du 10, 13, '', 0;
    endl_utf16 du 10, 13, 0
	clear du 1Bh, '[2J', 1Bh, '[H', 0;
	STD_OUTPUT_HANDLE = -11;
	STD_INPUT_HANDLE = -10
    HEAP_ZERO_MEMORY = 8
    
    char_buffer dw 256 dup(0)
    //free_blocks dd 4096 dup(0)

    MEM_COMMIT = 1000h
	MEM_RESERVE = 2000h
	PAGE_READWRITE = 4h
asm				
}
/*
defif BASESTRING == BSTRINGA
using section {
asm
	endl db 10, 13, '', 0;
    endl_utf16 db 10, 13, 0
	clear db 1Bh, '[2J', 1Bh, '[H', 0;
	STD_OUTPUT_HANDLE = -11;
	STD_INPUT_HANDLE = -10
    
    //char_buffer dw 256 dup(0)
    //free_blocks dd 4096 dup(0)

    MEM_COMMIT = 1000h
	MEM_RESERVE = 2000h
	PAGE_READWRITE = 4h
asm				
}
*/
