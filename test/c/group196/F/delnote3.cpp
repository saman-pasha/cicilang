namespace n { struct N { N() = delete; void m() = delete; struct I { I(int) = delete; }; ~N(); }; template <class T> struct G { G(T) = delete; void q() = delete; }; void f(int) = delete; }
void a() { n::N x; }
void b(n::N &x) { x.m(); }
void c() { n::N::I i(3); }
void d() { n::G<int> g(4); }
void e() { n::f(1); }
void h(n::G<int> &g) { g.q(); }
