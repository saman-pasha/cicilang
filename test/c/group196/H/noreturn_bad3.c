#include <stdlib.h>
static void f(int c) { int x = ({ if (c) return; 3; }); exit(x); }
static void g(int c) { do { ({ if (c) break; }); exit(1); } while (1); }
int main(int argc, char **argv) { char *p = malloc(4); if (!p) return 1; p[0] = 1; if (argc > 1) f(1); else g(1); (void)argv; return 0; }
