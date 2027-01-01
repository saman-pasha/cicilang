#include <stdlib.h>
#include <setjmp.h>
static void ab(int c); static void ba(int c) { if (c) ab(c - 1); }
static void ab(int c) { if (c > 9) exit(1); ba(c); }
int main(void) { char *p = malloc(4); if (!p) return 1; p[0] = 1; ab(3); return 0; }
