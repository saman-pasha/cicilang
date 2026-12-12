/* noreturn_switch.c (1.6.17, 1.6.128): a switch with no default label is left where no label takes the value -- each
   case of sw() ends the program, but a call of sw(7) goes on, and new memory still live at main's return is refused */
#include <stdlib.h>
static void sw(int c) { switch (c) { case 0: exit(0); case 1: abort(); } }
int main(void) {
    char *p = malloc(4);
    if (!p) return 1;
    p[0] = 1;
    sw(0);
    return 0;
}
