/* each element that a constant index names holds its own, and a member of a record's copy (1.6.201) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct R_1 { int *p; int k; };
static int *id_1(int *p) { return p; }
static int rec_1(void) { int x = 1; struct R_1 t[2] = { { &x, 1 }, { 0, 2 } }; { int y = 2; t[1].p = &y; printf("%d\n", *t[1].p); t[1].p = NULL; } return *t[0].p + t[0].k; }
static int two_1(void) { int x = 1; int *m[2][2] = { { &x, 0 }, { 0, 0 } }; { int y = 3; m[1][0] = &y; printf("%d\n", *m[1][0]); m[1][0] = &x; } return *m[0][0] + *m[1][0]; }
static int inrec_1(void) { struct { int *v[3]; int n; } s = { { 0 }, 0 }; int x = 4; s.v[0] = &x; { int y = 5; s.v[2] = &y; printf("%d\n", *s.v[2]); s.v[2] = 0; } return *s.v[0] + s.n; }
static int freed_1(void) { char *a = strdup("a"), *b = strdup("b"); if (!a || !b) { free(a); free(b); return 1; } char *v[2] = { a, b }; puts(v[0]); free(v[0]); puts(v[1]); free(v[1]); return 0; }
static const char *st_1(int i) { const char *n[2] = { "x", "y" }; char b[4] = "z"; n[1] = b; puts(n[1]); n[1] = "w"; return n[0]; }
static int main1(void) { printf("%d %d %d %d %s %d\n", rec_1(), two_1(), inrec_1(), freed_1(), st_1(0), *id_1(&(int){3})); return 0; }
// an array holds one key: a read of another element after one's local ended is refused
static int main2(void) {
    int a = 1; int *v[2] = { &a, 0 };
    { int b = 2; v[1] = &b; printf("%d\n", *v[1]); v[1] = 0; }
    printf("%d\n", *v[0]);
    return 0;
}
static const char *st_3(int i) { const char *n[2] = { "x", "y" }; return n[0]; }
static int main3(void) { printf("%s\n", st_3(0)); return 0; }
static const char *st_4(int i) { const char *n[2] = { "x", "y" }; return n[i]; }
static int main4(void) { printf("%s\n", st_4(0)); return 0; }
static const char *st_5(const char *a, int i) { const char *n[2] = { "x", "y" }; n[1] = a; return n[i]; }
static int main5(void) { printf("%s\n", st_5("k", 0)); return 0; }
struct R_6 { const char *n; int k; };
static const char *st_6(int i) { struct R_6 t[2] = { { "x", 1 }, { "y", 2 } }; const char *s = t[i].n; return s; }
static struct R_6 rv_6(int i) { struct R_6 t[2] = { { "x", 1 }, { "y", 2 } }; return t[i]; }
static int z_6(void) { char *v[2] = { 0 }; free(v[0]); v[1] = 0; free(v[1]); return 0; }
static int main6(void) { printf("%s %d\n", st_6(0), rv_6(1).k); return z_6(); }
// a copy of a struct holds one key: a member that points to a live object is refused after another's object ended
struct P_7 { int *a, *b; };
static int main7(void) {
    int x = 1; struct P_7 q;
    { int y = 2; struct P_7 p = { &x, &y }; q = p; printf("%d\n", *q.b); }
    printf("%d\n", *q.a);
    return 0;
}
int main(int c, char **v) { (void)c; (void)v; return main1() | main2() | main3() | main4() | main5() | main6() | main7(); }
