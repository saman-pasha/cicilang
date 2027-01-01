// 1.6.214: a cast by a typedef's name of the file or of a block, to the struct that it names, is a new object of it
extern "C" int printf(const char *, ...); struct P { int v; }; typedef P TP; using UP = TP; struct D { int v; D(int x) : v(x) {} }; typedef D TD;
int main() { using L = P; using LD = D; P p{5}; D d(7); const P &a = TP(p), &b = UP(p), &c = L(p); const D &e = TD(d), &f = LD(d); p.v = 1; d.v = 2; printf("%d %d %d %d %d %d %d %d %d\n", a.v, b.v, c.v, e.v, f.v, TP(P{6}).v, UP(P{8}).v, L(P{9}).v, TD(3).v); }
