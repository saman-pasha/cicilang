/* noreturn_cond_arm.c (1.6.128): a conditional with one arm that does not return goes on with the other arm's state --
   here the other arm frees nothing, and new memory still live at main's return is refused */
#include <stdio.h>
#include <stdlib.h>
int main(int argc, char **argv) {
    char *p = malloc(4);
    if (!p) return 1;
    p[0] = 1;
    argc > 3 ? exit(1) : (void)puts("on");
    return 0;
}
