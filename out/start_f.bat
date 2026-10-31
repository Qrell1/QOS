start compile_f.bat
PAUSE
qemu-system-i386 -drive file=bin\\osf.img,format=raw 
exit
qemu-system-i386 -fda bin\\osf.img,format=raw  -boot a -d int -no-reboot -no-shutdown
PAUSE