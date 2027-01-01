/* A DECLARATION THAT A GOTO JUMPS PAST (1.6.131; C17 6.8.6.1, 6.2.4/6): the object lives from its block's entry with no
   value, and what the code after the label gives it is followed -- an own pointer given memory and freed, a record's own
   field, a plain pointer set at the label, a for that declares a pointer (`not_checked' until 1.6.131) and one that
   declares an own pointer, a declaration that another path ran and left by a return, and the gotos that pass no
   declaration beside them. */
#include <stdio.h>
#include <stdlib.h>
struct S { own char *s; int k; };
static int f(int c) { int n = 0; if (c) goto in; { own char *a = malloc(1); free(a); return 0; in: a = malloc(2); n = 2; free(a); } return n; }
static int g(int c) { own char *p = malloc(3); int n = 1; if (c) goto out; { own char *q = malloc(2); free(q); n++; } out: free(p); return n; }
static int h(int c) { int n = 0; retry: ; { own char *p = malloc(4); n++; free(p); } if (n < c) goto retry; return n; }
static int forp(const char *s) { int n = 0; goto in; for (const char *p = s; *p; p++) { in: n++; break; } return n; }
static int forq(const char *s) { int n = 0; goto in; for (const char *p = s; *p; p++) { n++; in: p = s + n; } return n; }
static int foro(void) { int n = 0; goto in; for (own char *p = malloc(4); n < 3; n++) { in: p = malloc(2); p[0] = 'a'; free(p); } return n; }
static int blk(const char *s) { int n = 0; goto in; { const char *p = s; in: p = s + 1; n += *p; } return n; }
static int own_blk(void) { int n = 0; goto in; { own char *p = malloc(4); in: p = malloc(2); p[0] = 7; n = p[0]; free(p); } return n; }
static int rec(void) { int n = 0; goto in; { struct S v = { malloc(4), 1 }; in: v.s = malloc(2); v.k = 5; n = v.k; free(v.s); } return n; }
static int deep(void) { int n = 0; goto in; { own char *p = malloc(4); { int k = 3; in: k = 4; p = malloc(2); n = k; } free(p); } return n; }
int main(void) {
    printf("%d %d %d %d %d\n", f(0), f(1), g(0), g(1), h(3));
    printf("%d %d %d %d %d %d %d\n", forp("ab"), forq("abc"), foro(), blk("ab"), own_blk(), rec(), deep());
    return 0;
}
