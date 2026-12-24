extern "C" int printf(const char *, ...);
struct A { int a; int b = 4; int s() const { return a + b; } }; int x = 3; A g{x}; const A c{x}; const A &r{x}; const A &r2 = A{x}; const A &r3{A{x}};
int main() { printf("%d %d %d %d %d\n", g.b, c.b, r.b, r2.b, r3.b); }
extern A ge{x}; namespace n { A h{x}; struct B : A { int q; }; B bb{{x}, 2}; } A gd{.a = x}; struct W { static A sa; }; A W::sa{x}; inline A ia{x}; thread_local A ta{x}; struct Ar { int v[2]; int w = 9; int f(); }; Ar ga{{x, 1}}; Ar gb{x, 2}; const int *px = &x; struct Pp { const int *p; int z = 8; int f(); }; Pp gp{&x}; Pp gq{px}; struct Fn { int (*f)(); int k = 3; int g(); }; Fn gf{main};
struct Chk { Chk() { printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", ge.b, n::h.b, n::bb.b, gd.b, W::sa.b, ia.b, ta.b, ga.w, gb.w, gp.z, gq.z, gf.k); } } chk;
