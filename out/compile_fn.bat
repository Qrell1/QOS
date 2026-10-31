fasm bootf.asm "bin/bootf.bin"
fasm "../scr/bin/main.qsr" main.bin
PAUSE
copy /b bin\\bootf.bin + main.bin bin\\osf.img
PAUSE
exit