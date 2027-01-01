/* the two roads of && and || and of a conditional: a free, a call that does not return, an assignment on one of them */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
// a free in a conditional's arm and after a &&:
static int main1(void) {
    char *p = malloc(4), *q = malloc(4);
    if (p) p[0] = 'a';
    printf("%d\n", p ? p[0] : 0);
    p ? free(p) : (void)0;
    q && (free(q), 1);
    return 0;
}
// a call that does not return in an && or an ||, in a comma of a condition, in an initializer: which ends the path
static void die_2(int c) { exit(c); }
static int main2(int argc, char **argv) {
    char *p = malloc(4);
    p != NULL || (die_2(1), 0);
    p[0] = 'a'; printf("%c\n", p[0]);
    if (argc > 5 && (free(p), die_2(2), 1)) return 1;
    free(p);
    (void)argv;
    return 0;
}
static int main3(int c, char **v) { (void)v; char *q = NULL; if (c < 5 && (q = strdup("a")) != NULL) { puts(q); free(q); } char *r; if (!(r = strdup("b")) || c > 9) { free(r); return 1; } puts(r); free(r); return 0; }
static int main4(int c, char **v) { (void)v; char *q = malloc(4), *p = malloc(4); if (!q || !p) { free(q); free(p); return 1; } if (!(c > 5 && q[0])) puts("x"); free(q); free(p); return 0; }
static void die_5(const char *s) { puts(s); exit(3); } static int main5(void) { char *q = malloc(4); q || (die_5("m"), 0); q[0] = 0; int n = q ? (free(q), 1) : 0; printf("%%d\n", n); FILE *f = fopen("/dev/null", "r"); if (f && fgetc(f) == EOF && !ferror(f)) puts("eof"); if (f) fclose(f); return 0; }
static int main6(void) { char *l = NULL; int n = 0; while (n < 3 && (l = strdup("a")) != NULL) { n++; free(l); } printf("%%d\n", n); return 0; }
int main(int c, char **v) { (void)c; (void)v; return main1() | main2(c, v) | main3(c, v) | main4(c, v) | main5() | main6(); }
