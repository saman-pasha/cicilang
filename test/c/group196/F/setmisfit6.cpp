int g(int); int g(long); int h(int x) { return x; } int h(long x) { return 2; }
typedef double (*FP)(int); struct A { int m(FP); int n(FP); int n(int); static int s(FP); A(FP, int); int operator()(FP); int operator[](FP); }; void v(void *); void b(bool); void i(int); struct B { B(FP); }; void bb(B);
int f1(A &a) { return a.m(g); }
int f2(A &a) { return a.n(h); }
int f3() { return A::s(g); }
int f4() { A a(g, 1); return 0; }
int f5(A &a) { return a(g); }
int f6(A &a) { return a[g]; }
void f7() { v(g); }
void f8() { b(h); }
void f9() { i(g); }
void fa() { bb(g); }
void fb() { B b(g); }
void fc() { auto l = [](FP) {}; l(g); }
void fd() { FP p = new FP(g) ? 0 : 0; }
void fe() { FP p; p = static_cast<FP>(g); }
void ff() { FP p; p = (FP)g; }
void fg() { FP p; p = FP(h); }
void fh() { FP p = nullptr; p = p ? p : g; }
void fi(FP q) { q(g); q == g; }
int fj() { return g; }
void fk() { int x = g; bool y = h; void *z = g; x = g; }
void fl() { throw g; }
void fm() { if (g) ; !g; g; g + 1; -g; *g; }
