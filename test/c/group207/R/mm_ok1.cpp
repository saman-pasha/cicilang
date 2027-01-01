extern "C" int printf(const char *, ...); extern "C" void *malloc(unsigned long); extern "C" void free(void *);
struct A { int x; virtual ~A() {} }; struct P { int a, b, c; };
int two() { int s = 0; { int p = 1; int &a = p; s += a; } { int q = 2; int &a = q; s += a; } { A a; a.x = 3; A *z = (A *)&a; s += z->x; } return s; }
int binds() { int s = 0; { auto [a, b, c] = P{1, 2, 3}; s += a + b + c; } { int q[3] = {1, 2, 3}; auto &[a, b, c] = q; for (int &z : q) z += b; s += q[2]; }
  { A a; a.x = 4; A &b = a; if (A *z = dynamic_cast<A *>(&b)) s += z->x; } return s; }
int outer() { int v = 1; int &a = v; { int a = 5; a++; } a = 9; int *q = &a; *q += 1; return v; }
int inner(int &a) { { int *a = (int *)malloc(4); *a = 3; free(a); } a = 7; return a; }
int loop() { int s = 0; for (int k = 0; k < 3; ++k) { int &a = s; a += k; } int a = 2; int *p = (int *)&a; *p += s; return *p; }
int sw(int k) { int v = k; switch (k) { case 1: { int &r = v; r = 10; break; } default: { int &r = v; r = 20; } } int r = 1; int *z = (int *)&r; return v + *z; }
int fors() { int v = 0, s = 0; for (int &a = v; a < 2; a++) s++; for (int &a = s; a < 4; a++) v++; int a = 4; int *z = (int *)&a; return s * 10 + v + *z; }
int main() { int w = 0; printf("%d %d %d %d %d", two(), binds(), outer(), inner(w), loop()); printf(" %d %d %d\n", sw(1), sw(2), fors()); }
