// Smart Artix bring-up demo: blinks LED1/LED2, prints over UART2 (115200 8N1),
// and reports KEY1/KEY2 (gp_i[1:0], 1 = pressed).
#include <stdint.h>

#include "demo_system.h"
#include "gpio.h"
#include "timer.h"

int main(void) {
  timer_init();
  timer_enable(25000000);  // 0.5 s at 50 MHz

  uint64_t last = get_elapsed_time();
  uint32_t leds = 0x1;

  puts("Ibex on Smart Artix\n");

  while (1) {
    uint64_t now = get_elapsed_time();
    if (now != last) {
      last = now;
      uint32_t keys = read_gpio(GPIO_IN_DBNC) & 0x3;

      // KEY1 held: both LEDs on; otherwise alternate them.
      leds = (keys & 0x1) ? 0x3 : (leds == 0x1 ? 0x2 : 0x1);
      set_outputs(GPIO_OUT, leds);

      puts("tick ");
      puthex(now);
      puts(" keys ");
      puthex(keys);
      putchar('\n');
    }
    asm volatile("wfi");
  }
}
