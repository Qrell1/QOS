fasm boot.asm "bin/boot.bin"
fasm "../scr/bin/main.qsr" main.bin
copy /b bin\\boot.bin + main.bin bin\\os.img
PAUSE
exit