org 0x7C00
bits 16

global start_

start_:
	cli
	xor ax, ax
	mov ds, ax
	mov es, ax
	
	; -------------------------------
	; Set Graphics mod(also clears screen)
	; -------------------------------
	mov ah, 0x00
	; sets video mode
	mov al, 0x03
	int 0x10
	
	
	mov [boot_drive], dl
	
	; -------------------------------
	; Load kernel using LBA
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
	; -------------------------------
bits 32
pm_start:
	mov ax, 0x10
	mov ds, ax
	mov es, ax
	mov ss, ax
	
	mov esp, 0x90000
	
	jmp 0x10000          ; jump to kernel entry (physical addr)
	
	; -------------------------------
	; GDT (flat memory)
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
	; Reads *N* sectors from LBA 1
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
	; Boot signature
	; -------------------------------
	times 510-($-$$) db 0
	dw 0xAA55
	
