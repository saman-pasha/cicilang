#include <stdio.h>
typedef struct Node { struct Node *next; int v; } Node;
typedef int T;
struct Q { T T; Node *Node; };
static int f(Node *Node) { return Node->v; }
static int g(T T) { struct Q q = { T, 0 }; return q.T; }
static int h(a) T a; { T T = a; return T + 1; }
static int k(void) { T T = 3; { typedef int T; T b = 2; (void)b; } goto T; T: return T; }
static int m(void) { Node Node = { 0, 4 }; struct Node *p = &Node; return p->v; }
static int n(int c) { switch (c) { case 1: { T a = 2; int T = a; return T; } default: { T b = 7; return b; } } }
static int o(void) { int s = 0; for (T T = 0; T < 3; T++) s += T; T u = s; return u; }
static int p(int T) { return (T); }
static int q(T (*T)(int), int a) { return T(a); }
int main(void) { Node a = { 0, 9 }; printf("%d %d %d %d %d %d %d %d %d %d\n", f(&a), g(2), h(4), k(), m(), n(1), n(2), o(), p(3), q(g, 8)); return 0; }
