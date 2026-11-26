sigrom.bin: sigrom.o
	ld65 -C sigrom.cfg sigrom.o -o sigrom.bin

sigrom.o: sigrom.s
	ca65 sigrom.s -l sigrom.lst -o sigrom.o

program: sigrom.bin
	minipro -p 27C128@DIP28 -y -w sigrom.bin 

clean:
	$(RM) sigrom.bin sigrom.o sigrom.lst sigrom.map
