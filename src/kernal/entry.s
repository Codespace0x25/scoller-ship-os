	; booted to 32 bit mode in somthing more then the secter 0
	; you are now in teh entry file this is to do stuff for the
	; kernal that cant be done in c and comes befor the Kmain
	; now you are in the kernal your job is to set up a new GDT interface
	; also to set up A IDT so you can catch aseptsons and other thans
	; also you are to set up the pic and or Apic
	; you also have to set up reading form a file system
	; you also have to hanld  task scaglering
	; along with paging and memory mangment.
bits 32
global _start
	; lets the assimblery know about Kmain so you can call it.
extern Kmain


_start:
	call Kmain

	; if at any point that Kmain returns this will hlt the cpu. 
.hang:
	hlt
	jmp .hang
