// 1.6.214: a typedef declared again of itself in C++ ([dcl.typedef]/3)
typedef int T; typedef T T; typedef struct { int a; } U; typedef U U; typedef U *P; typedef P P; typedef int F(T); typedef F F; typedef T V[2]; typedef V V; typedef const T C; typedef C C; typedef struct S S; typedef S S; typedef S *S2; typedef S2 S2; struct S { int k; }; typedef enum { ea = 4 } E; typedef E E;
int f(T x) { return x; }
int main(void) { T t = 3; U u = { 4 }; P p = &u; F *g = f; V v = { 1, 2 }; C c = 5; S s = { 6 }; E e = ea; { typedef long T; T z = 1; t += z; typedef T T; T y = 2; t += y; } return t + p->a - 10 + g(1) - 1 + v[1] - 2 + c - 5 + s.k - 6 + e - 4; }
namespace n { typedef int T; typedef T T; using W = long; using W = W; T k = 2; }
int blk() { U u = { 4 }; int t = 0; { using U = U; U v = { 5 }; t += v.a; } { typedef U *U; U q = &u; t += q->a; } return t; }
