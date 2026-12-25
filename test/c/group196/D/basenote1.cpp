struct B { int a; }; struct D1 : B { int c; }; struct D2 : B { D2(int); };
void a(D1 &); void b(const D1 &); void c(D1 &&); void d(D1); void e(D2 &); void f(const D2 &); void g(D2 &&); void h(D2);
void t(B x, const B y) { a(x); b(x); c(x); d(x); e(x); f(x); g(x); h(x); a(y); b(y); c(B()); a(B()); b(B()); (void)(D1)x; (void)static_cast<D2>(x); (void)D2(x); D1 z(x); D2 w = x; }
struct M { void a(D1 &); void a(int, int); void b(const D1 &); void b(int, int); void c(D1); void c(int, int); }; void u(B x) { M().a(x); M().b(x); M().c(x); }
