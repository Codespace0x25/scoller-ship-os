# CodeVoid Basic OS — Makefile

ASM     = nasm
CC      = clang
LD      = ld

SRC     = src
BUILD   = build
BOOT    = $(SRC)/boot/boot.s
KERNEL_C = $(SRC)/kernal/kmain.c
KERNEL_ASM = $(SRC)/kernal/entry.s

BOOT_BIN = $(BUILD)/boot.bin
KERNEL_ELF = $(BUILD)/kernel.elf
KERNEL_BIN = $(BUILD)/kernel.bin
OS_IMAGE = $(BUILD)/os.img

CFLAGS = -std=c99 -ffreestanding -O2 -m32 \
         -Wall -Wextra -Wno-builtin-declaration-mismatch \
         -fno-pic -fno-pie -mno-red-zone -fno-stack-protector \
         -nostdlib -nostdinc
ASFLAGS = -f elf32
LDFLAGS = -m elf_i386 -Ttext 0x10000 --oformat binary

.PHONY: all clean run

all: $(OS_IMAGE)

# ----------------------------------------------------------
# Bootloader (raw binary)
# ----------------------------------------------------------
$(BOOT_BIN): $(BOOT)
	@mkdir -p $(BUILD)
	$(ASM) -f bin $< -o $@

# ----------------------------------------------------------
# Kernel objects (32-bit freestanding)
# ----------------------------------------------------------
$(BUILD)/kmain.o: $(KERNEL_C)
	@mkdir -p $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/entry.o: $(KERNEL_ASM)
	@mkdir -p $(BUILD)
	$(ASM) $(ASFLAGS) $< -o $@

# ----------------------------------------------------------
# Kernel binary
# ----------------------------------------------------------
$(KERNEL_BIN): $(BUILD)/kmain.o $(BUILD)/entry.o
	$(LD) $(LDFLAGS) -o $@ $^

# ----------------------------------------------------------
# Combine bootloader + kernel
# ----------------------------------------------------------
$(OS_IMAGE): $(BOOT_BIN) $(KERNEL_BIN)
	cat $(BOOT_BIN) $(KERNEL_BIN) > $(OS_IMAGE)

# ----------------------------------------------------------
# Run in QEMU
# ----------------------------------------------------------
run: $(OS_IMAGE)
	qemu-system-x86_64  $(OS_IMAGE)

# ----------------------------------------------------------
# Clean
# ----------------------------------------------------------
clean:
	rm -rf $(BUILD)
