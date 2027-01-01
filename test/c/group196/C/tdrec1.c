// 1.6.214: each record of no tag that a typedef names is a type of its own, two of the same members too
#include <stdio.h>
typedef struct { float x, y; } Vec;
typedef struct { float x, y; } Point;
typedef struct { int n; } *IP;
typedef struct { int n; } *JP;
typedef union { int a; long b; } UA;
typedef union { int a; long b; } UB;
typedef struct { int v; } Node, *NodePtr;
#define kind(v) _Generic((v), Vec: "vec", Point: "point", IP: "ip", JP: "jp", UA: "ua", UB: "ub", NodePtr: "node", default: "other")
int one(void) { typedef struct { int p; } L; L l = { 5 }; { typedef struct { int p, q; } L; L m = { 1, 2 }; l.p += m.q + (int)sizeof(L); } return l.p + (int)sizeof(L); }
int two(void) { typedef struct { char c[7]; } L; L l = { "ab" }; L *q = &l; return (int)sizeof *q + q->c[1]; }
int main(void) {
  Vec v = { 1, 2 }; Point p = { 3, 4 }; IP i = 0; JP j = 0; UA ua = { 1 }; UB ub = { 2 }; Node n = { 7 }; NodePtr np = &n;
  printf("%s %s %s %s %s %s %s %s\n", kind(v), kind(p), kind(i), kind(j), kind(ua), kind(ub), kind(&v), kind(np));
  printf("%s %s\n", _Generic(&p, Vec *: "vec*", Point *: "point*"), _Generic(&v, Point *: "point*", Vec *: "vec*"));
  printf("%d %d %d\n", __builtin_types_compatible_p(Vec, Point), __builtin_types_compatible_p(Node *, NodePtr), __builtin_types_compatible_p(IP, JP));
  Node m = *np; *np = (Node){ m.v + 1 }; printf("%d %d %d %d\n", n.v, m.v, one(), two()); return 0;
}
