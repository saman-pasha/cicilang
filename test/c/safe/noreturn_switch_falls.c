/* noreturn_switch_falls.c (1.6.128): a switch whose last label's statements reach its end is left there -- the default
   of sw() writes a line and falls out of the switch, and new memory still live at main's return is refused */
#include <stdio.h>
#include <stdlib.h>
static void sw(int c) { switch (c) { case 0: exit(0); case 1: abort(); default: fputs("other\n", stderr); } }
int main(void) {
    char *p = malloc(4);
    if (!p) return 1;
    p[0] = 1;
    sw(0);
    return 0;
}
