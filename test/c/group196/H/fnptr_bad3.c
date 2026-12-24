#include <stdlib.h>
static void other(int c) { (void)c; }
int main(int argc, char **argv) { void (*f)(int) = exit; if (argc > 1) f = other; char *p = malloc(4); if (!p) return 1; p[0] = 1; f(3); (void)argv; return 0; }
