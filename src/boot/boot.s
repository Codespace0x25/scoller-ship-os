	; -------------------------------
	; You will be working with in real mode here as 
	; computers start off in 16 real mode
	; your jobe is to make it to 32 bit mode 
	; https://osdev.wiki/wiki/Real_Mode
	; -------------------------------
org 0x7C00
bits 16


	; -------------------------------
	; The is where the code stats exicuting
	; -------------------------------
global start_

	
start_:
	cli
	xor ax, ax
	mov ds, ax
	mov es, ax
	
	; -------------------------------
	; Set Graphics mod(also clears screen)
	; https://osdev.wiki/wiki/How_do_I_set_a_graphics_mode
	; -------------------------------
	mov ah, 0x00
	mov al, 0x03
	int 0x10
	
	
	mov [boot_drive], dl
	
	; -------------------------------
	; Load kernel using LBA
	; using the ata bios interface
	; using interupt 13
	; https://osdev.wiki/wiki/Disk_access_using_the_BIOS_(INT_13h)
	; -------------------------------
	mov ax, 0x1000       ; ES = 0x1000 (physical 0x10000)
	mov es, ax
	xor bx, bx           ; BX = 0
	mov si, dap
	mov dl, [boot_drive]
	mov ah, 0x42         ; INT 13h extended read
	int 0x13             ; read kernel
	jc $                 ; hang if error
	
	; -------------------------------
	; Enable A20
	; this makes it posable to acsess full memroy space
	; in 32 bit mode
	; https://osdev.wiki/wiki/A20_Line
	; -------------------------------
	in   al,0x92
	or   al,00000010b
	out  0x92,al
	
	; -------------------------------
	; Enter protected mode
	; -------------------------------
	lgdt [gdtdesc]
	
	cli
	mov eax, cr0
	or  eax, 1
	mov cr0, eax
	
	jmp 0x08:pm_start    ; far jump → protected mode
	
	; -------------------------------
	; 32-bit mode begins
	; this gives the ability to move to c
	; and not pull your hair out
	; https://osdev.wiki/wiki/Protected_Mode
	; -------------------------------
bits 32
pm_start:
	mov ax, 0x10
	mov ds, ax
	mov es, ax
	mov ss, ax
	
	mov esp, 0x900000
	
	jmp 0x10000          ; jump to kernel entry (physical addr)
	
	; -------------------------------
	; GDT (flat memory)
	; https://osdev.wiki/wiki/Global_Descriptor_Table
	; -------------------------------
bits 16
gdt_start:
	dq 0x0000000000000000     ; null
	dq 0x00CF9A000000FFFF     ; code
	dq 0x00CF92000000FFFF     ; data
gdt_end:
	
gdtdesc:
	dw gdt_end - gdt_start - 1
	dd gdt_start
	
	; -------------------------------
	; Disk Address Packet for INT 13h
	; Reads 1 sectors from LBA 1
	; -------------------------------
dap:
	db 0x10       ; size
	db 0x00
	dw 1          ; <<--- CHANGE THIS TO KERNEL SECTORS
	dw 0x0000     ; offset
	dw 0x1000     ; segment
	dq 1          ; LBA = 1
	
boot_drive: db 0
	
	; -------------------------------
	; Boot signature; magic numbner
	; -------------------------------
	times 510-($-$$) db 0
	dw 0xAA55
	
