// welcome to C here you are know in C a better lang, now first we are going to
// just put hello world ot screen as all good programs should.

// now you are in protected mode you cant just call bios interups beacse as soon
// as you jumped to 32 bit mode those interups nolonger exist
// so know you righting every from scratch.
// now you can use some libs like stdint.h as this just give types that make is
// simpler so you dont have to rememnber every bit size of every type

#include <stdint.h>
#include <stddef.h>

// since we dont have any bios interups we have to find another way to draw
// stuff to screen thangflully we can just poke in to memory at 0xB8000 and
// wright raw bits there to draw text this is a linerar char buffer any time
// you put anything where it will almost imedtoly be displayed. we can use it to
// make a putC funsion.
static void putc(char c) {
  static int curser_x = 0;
  static int curser_y = 0;
  volatile uint16_t *vga = (volatile uint16_t *)0xB8000;

  // write the character at the correct spot
  vga[curser_x++] = (uint16_t)c | (0x0F << 8);
}

static void puts(const char *str) {
  int inc = 0;
  while (str[inc] != '\0') {
    putc(str[inc]);
    inc++;
  }
}

void Kmain(void) {
  char *msg = "hello world!\0";
  puts(msg);

  for (;;)
    __asm__ volatile("hlt");
}
