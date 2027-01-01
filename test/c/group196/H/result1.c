/* a local that takes two allocating calls' results (1.6.201) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int f_1(char **o) { char *p = malloc(4); if (!p) return -1; strcpy(p, "f"); *o = p; return 0; }
static int g_1(char **o) { char *p = malloc(4); if (!p) return 2; strcpy(p, "g"); *o = p; return 0; }
static int two_1(void) { char *p, *q; int r = f_1(&p); if (r) return 1; r = g_1(&q); if (r) { free(p); return 1; } printf("%s%s\n", p, q); free(p); free(q); return 0; }
static int rev_1(void) { char *p = NULL, *q = NULL; int r; r = f_1(&p); if (r == 0) r = g_1(&q); if (r == 0) printf("%s%s\n", p, q); free(p); free(q); return r; }
static int loop_1(int n) { int r = 0, c = 0; for (int i = 0; i < n; i++) { char *p; r = f_1(&p); if (r != 0) continue; c += p[0]; free(p); r = g_1(&p); if (r != 0) break; c += p[0]; free(p); } return c; }
static int again_1(void) { char *p; int r = f_1(&p); if (r) return 1; free(p); r = f_1(&p); if (r) return 2; r = p[0]; free(p); return r == 'f' ? 0 : 1; }
static int main1(void) { return two_1() + rev_1() + (loop_1(2) == 0) + again_1(); }
int main(int c, char **v) { (void)c; (void)v; return main1(); }
