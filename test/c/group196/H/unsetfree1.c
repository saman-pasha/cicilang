/* a plain pointer with no initializer, freed where the roads that reach the free gave it a value: a test that leaves, a function that may not return, each case, a goto, an out-parameter */
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static void chk(int c) { if (!c) exit(3); }
static int mk(char **q) { *q = strdup("m"); return *q == NULL; }
static int a(int c) { char *p; if (c) p = strdup("a"); chk(c); puts(p); free(p); return 0; }
static int b(int c) { char *p; if (c) p = strdup("b"); assert(c); free(p); return 0; }
static int d(int c) { char *p; switch (c) { case 1: p = strdup("d"); break; default: return 0; } free(p); return 1; }
static int e(int c) { char *p; if (c) p = strdup("e"); else p = NULL; free(p); return 2; }
static int f(void) { char *p; if (mk(&p)) return 1; puts(p); free(p); return 3; }
static int g(void) { char *p; int n = 0; do { p = strdup("g"); if (p) break; } while (++n < 3); free(p); return n; }
static int h(int c) { char *p; if (c) goto one; p = strdup("h"); goto out; one: p = strdup("i"); out: puts(p); free(p); return 4; }
int main(void) { return a(1) + b(1) + d(0) + d(1) + e(0) + e(1) + f() + g() + h(0) + h(1) - 16; }
