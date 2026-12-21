#include <stdio.h>
#include "mmio.h"

#define N 1000

static inline unsigned long mcycle(void)
{
#ifdef MYCPU_NO_ZICSR
    return 0; /* no CSRs on this arch; q3store is only measured on T5 */
#else
    unsigned long c;
    __asm__ volatile("csrr %0, mcycle" : "=r"(c));
    return c;
#endif
}

/* 8 stores back to back to one word (sw sets all four strobes) */
#define STORE8(p)                                                           \
    __asm__ volatile(                                                       \
        "sw %1,0(%0)\n sw %1,0(%0)\n sw %1,0(%0)\n sw %1,0(%0)\n"           \
        "sw %1,0(%0)\n sw %1,0(%0)\n sw %1,0(%0)\n sw %1,0(%0)\n" ::"r"(p), \
        "r"(0x123456)                                                       \
        : "memory")

static volatile unsigned ram_word;

static unsigned long run(volatile unsigned *p)
{
    unsigned long t0 = mcycle();
    for (int i = 0; i < N; i++)
        STORE8(p);
    return mcycle() - t0;
}

int main(void)
{
    volatile unsigned *palette0 =
        (volatile unsigned *) (VGA_BASE + VGA_PALETTE);
    unsigned long ram = run(&ram_word);
    unsigned long vga = run(palette0);
    printf("RAM: %lu cycles/iter\n", ram / N);
    printf("VGA: %lu cycles/iter\n", vga / N);
    return 0;
}
