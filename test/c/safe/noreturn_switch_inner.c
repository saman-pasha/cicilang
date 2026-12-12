/* noreturn_switch_inner.c (1.6.128): a case label in an inner block enters after the statement that ends the path -- sw(1)
   jumps into the block, leaves the switch and returns, and new memory still live at main's return is refused */
#include <stdlib.h>
static void sw(int c) { switch (c) { default: exit(1); { case 1: ; } } }
int main(void) {
    char *p = malloc(4);
    if (!p) return 1;
    p[0] = 1;
    sw(1);
    return 0;
}
