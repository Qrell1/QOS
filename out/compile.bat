fasm boot.asm "bin/boot.bin"
start compile_kernel.bat
copy /b bin\\boot.bin + main.bin bin\\os.img
exit