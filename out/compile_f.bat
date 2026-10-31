fasm bootf.asm "bin/bootf.bin"
PAUSE
start compile_kernel.bat
PAUSE
copy /b bin\\bootf.bin + main.bin bin\\osf.img
PAUSE
exit