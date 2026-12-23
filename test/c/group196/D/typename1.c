// an operand's type by the typedef that names it, in each error of an expression (1.6.196)
#include <stddef.h>
typedef struct node { struct node *next; int v; } node;
typedef node *np;
typedef unsigned long ul;
static int s1(node *n) { return n->nxt->v; }
static int s2(np n) { return n.v + n->w; }
static int s3(node n) { return n + 1; }
static int s4(np a, np b) { return a + b; }
static int s5(np a) { return a * 2; }
static int s6(np a, int i) { return a == i; }
static int s7(np a, char *c) { return a == c; }
static np s8(char *c) { return c; }
static ul s9(np n) { return n; }
static void t1(np n) { n = 5; *n = 5; n = &n; }
static void t2(node n) { if (n) return; !n; -n; ~n; }
int main(void) { return s1(0); }
