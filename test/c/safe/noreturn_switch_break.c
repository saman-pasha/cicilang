/* noreturn_switch_break.c (1.6.128): a switch that a break leaves is no end of every path -- sw(1) returns, and new
   memory still live at main's return is refused */
#include <stdlib.h>
static void sw(int c) { switch (c) { case 0: exit(0); case 1: break; default: abort(); } }
int main(void) {
    char *p = malloc(4);
    if (!p) return 1;
    p[0] = 1;
    sw(0);
    return 0;
}
