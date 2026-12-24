int seen; void sf(int *p) { seen += *p; } struct Fn { int operator()(int x) const { return x + 1; } };
struct A { static void (*sb)(int *); static const Fn f; static int (&rf)(int); void go(int *p) { sb(p); } static void st(int *p) { sb(p); } int h() { return f(3); } int hr() { return rf(3); } struct N { void m(int *p) { sb(p); } }; }; void (*A::sb)(int *) = sf; const Fn A::f{}; int k9(int x) { return x * 9; } int (&A::rf)(int) = k9;
struct B : A { void gb(int *p) { sb(p); } int hb() { return f(5); } };
int main() { A a; int k = 2; a.go(&k); A::st(&k); B b; b.gb(&k); A::N n; n.m(&k); auto l = [](int *p) { A::sb(p); }; l(&k); return seen - 10 + a.h() - 4 + b.hb() - 6 + a.hr() - 27; }
