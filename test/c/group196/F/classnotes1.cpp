namespace n { struct A { int j;
  const int k; }; void h(A &a) { a = a; A b; a.k = 1; } }
struct A { const int k; };
void f(A *p, A &b) { *p = *p; b = b; A c; b.k = 2; }
namespace m { struct T { struct A { int j;
  const int k; }; }; }
void g(n::A &a, m::T::A &c) { a = a; c = c; a.k = 1; c.k = 2; }
