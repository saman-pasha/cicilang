extern "C" int printf(const char *, ...);
struct A { int a; A(int x) : a(x) { printf("+%d ", a); } A(const A &o) : a(o.a + 100) {} ~A() { printf("-%d ", a); } }; struct L : A { int k = 9; };
L mk(int n) { if (n) return { n }; return { { 1 }, 2 }; } L mk2() { L l{ 6 }; return l; } struct W { L l; W() : l{ 3 } {} }; struct V { L l{ 4 }; int q = l.k; };
int main() { { L a = mk(5); printf("%d %d %d\n", a.a, a.k, 1); } { L b = mk(0); L c = mk2(); printf("%d %d %d\n", b.k, c.a, c.k); } { W w; V v; printf("%d %d %d\n", w.l.k, v.l.k, v.q); } printf("\n"); }
