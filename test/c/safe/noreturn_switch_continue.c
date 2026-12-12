/* noreturn_switch_continue.c (1.6.128): a switch that a continue leaves is no end of every path -- the continue of sw()
   goes to the do's condition, which ends the loop, and new memory still live at main's return is refused */
#include <stdlib.h>
static void sw(int c) { do { switch (c) { case 0: continue; default: exit(1); } } while (0); }
int main(void) {
    char *p = malloc(4);
    if (!p) return 1;
    p[0] = 1;
    sw(0);
    return 0;
}
