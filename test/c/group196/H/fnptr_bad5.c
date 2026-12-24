#include <stdlib.h>
static void die(int c) { exit(c); }
static void other(int c) { (void)c; }
int main(void) { void (*die)(int) = other; char *p = malloc(4); if (!p) return 1; p[0] = 1; die(3); return 0; }
int g(void) { die(1); return 0; }
