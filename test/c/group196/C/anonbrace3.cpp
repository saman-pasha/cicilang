// 1.6.214: the empty braces of an anonymous union whose struct has default member initializers, in an aggregate and beside a member that constructs
extern "C" int printf(const char *, ...);
struct S { int t; union { struct { int a = 5, b = 6; }; long l; }; };
struct V { int t; struct { int c = 7; int d; }; int e = 3; };
struct Ec { int v; Ec(int x) : v(x) {} }; struct W { Ec q; union { struct { int a = 5, b = 6; }; long l; }; };
int main() { S s{1, {}}; S s2{2}; V v{1, {}}; V v2{1}; W w{3, {}}; W w2{4}; printf("%d %d %d %d %d %d\n", s.t, s.a, s.b, s2.a, s2.b, v.c + v.d + v.e); printf("%d %d %d %d %d\n", v2.c, w.q.v, w.a, w.b, w2.b); }
