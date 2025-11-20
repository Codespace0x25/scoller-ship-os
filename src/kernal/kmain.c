
static void putc(const char c) {
  static int x = 0;
  volatile unsigned short *vga = (volatile unsigned short *)0xB8000;
  vga[x] = (unsigned short)(c | (0x0f << 8));
  x++;
}

void Kmain(void) {
  putc('h');
  putc('e');
  putc('l');
  putc('l');
  putc('o');
  putc(' ');
  putc('w');
  putc('o');
  putc('r');
  putc('l');
  putc('d');
  putc('!');
  

  for (;;)
    __asm__ volatile("hlt");
}
