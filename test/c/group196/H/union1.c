/* unions with an own member: tested, freed by the tag, given again, in a loop, a member taken out of */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct val { int k; union { own char *s; int n; } u; };
union u { own char *o; char *p; };
static int one(int k) { struct val v; v.k = k; if (k) v.u.s = strdup("one"); else v.u.n = 3; if (v.k) puts(v.u.s); if (v.k) free(v.u.s); return 0; }
static int two(void) { struct val v; v.k = 1; v.u.s = strdup("two"); if (!v.u.s) return 1; printf("%s %c\n", v.u.s, v.u.s[0]); free(v.u.s); v.k = 0; v.u.n = 4; return v.u.n; }
static int four(void) { union { own char *s; int n; } x; x.s = strdup("4"); char *q = x.s; x.n = 3; puts(q); free(q); return x.n; }
static int five(int c) { union { own char *s; long n; } x; x.s = strdup("5"); if (x.s == NULL) return 1; if (c) { puts(x.s); free(x.s); return 0; } free(x.s); x.s = strdup("6"); puts(x.s); free(x.s); x.s = 0; return 0; }
static int six(void) { struct val v; v.k = 1; v.u.s = strdup("six"); for (int i = 0; i < 2; i++) { free(v.u.s); v.u.s = strdup("loop"); } puts(v.u.s); free(v.u.s); return 0; }
static int seven(void) { union u v; v.o = strdup("abc"); if (!v.o) return 1; v.o[0] = 'z'; printf("%c%c\n", v.p[0], v.p[1]); int r = v.p[2]; free(v.o); return r; }
static void rel(struct val *v) { if (v->k) free(v->u.s); v->k = 0; }
static int eight(void) { struct val v; v.k = 1; v.u.s = strdup("eight"); puts(v.u.s); rel(&v); return v.k; }
static int nine(void) { struct val a[2]; for (int i = 0; i < 2; i++) { a[i].k = i; if (i) a[i].u.s = strdup("nine"); else a[i].u.n = 9; } printf("%d %s\n", a[0].u.n, a[1].u.s); rel(&a[1]); return a[1].k; }
int main(void) { one(0); one(1); printf("%d\n", two()); printf("%d\n", four()); five(0); five(1); six(); printf("%d\n", seven()); printf("%d %d\n", eight(), nine()); return 0; }
