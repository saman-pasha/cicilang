#include <stdio.h>
struct S { int a; struct { long x; char c; }; char d; }; struct T { char a; struct { char c; long x; }; char d; }; struct U { int a : 3; struct { int b : 4; int c : 5; }; int d : 6; }; struct V { char z; struct { short s; char t; }; struct { char u; int v; }; char w; };
struct W { struct { double d; int i; }; int j; W() : d(1), i(2), j(3) {} int sum() { return (int)d + i + j; } }; struct X { struct { char c = 5; int k = 6; }; char e = 7; }; template<class A, class B> struct P { struct { A a; B b; }; char c; };
#define O(T, m) (int)__builtin_offsetof(T, m)
struct U2 { struct { int b : 31; }; int d : 1; };
int main() { printf("%d ", (int)sizeof(U2)); printf("%d %d %d %d\n", (int)sizeof(S), O(S, x), O(S, c), O(S, d)); printf("%d %d %d %d\n", (int)sizeof(T), O(T, c), O(T, x), O(T, d)); printf("%d %d\n", (int)sizeof(U), (int)alignof(U)); printf("%d %d %d %d %d %d\n", (int)sizeof(V), O(V, s), O(V, t), O(V, u), O(V, v), O(V, w));
  U u = {}; u.b = 7; u.d = 20; u.a = 3; printf("%x %x %x\n", ((int *)&u)[0], ((int *)&u)[1], ((int *)&u)[2]); W w, w2 = w; printf("%d %d %d %d\n", (int)sizeof(W), O(W, j), w2.sum(), w.i); X x, y = x; y.k++; x = y; printf("%d %d %d %d\n", (int)sizeof(X), x.c, x.k, x.e);
  typedef P<char, long> Q; Q q; q.a = 1; q.b = 2; q.c = 3; Q r = q; printf("%d %d %d %d\n", (int)sizeof(Q), O(Q, b), O(Q, c), (int)r.b + r.c); S s = { 1, 2, 3, 4 }; auto t = s; printf("%d %d %d\n", t.a, t.c, t.d); return 0; }
