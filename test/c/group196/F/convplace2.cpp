// ... and the operands that have none (1.6.214)
struct S { int v; operator int &() { return v; } }; struct K { int v; operator const int &() const { return v; } }; struct X { int v; explicit operator int &() { return v; } }; struct N { int v; operator int() const { return v; } }; struct A { int x; };
void f(S s, K k, X x, N n, const S cs, A a) { s += 1; k += 1; x += 1; n += 1; cs += 1; a += 1;
  ++s; ++k;
  ++x; ++n;
  ++cs; s += a;
  s = 3; }
