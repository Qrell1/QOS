fasm boot.asm "bin/boot.bin"
start compile_kernel_debug.bat
PAUSE
copy /b bin\\boot.bin + main.bin bin\\os.img
exit