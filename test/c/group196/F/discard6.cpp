extern "C" int printf(const char *, ...);
struct D { int v; D(int k) : v(k) { printf("+%d ", v); } ~D() { printf("~%d ", v); } D operator++() { return D(60); } D operator()(int k) const { return D(k); } D operator[](int k) { return D(k); } operator int() const { return v; } };
D mk(int k) { return D(k); } struct T { D (*f)(int); D (*t[2])(int); D (D::*m)(int) const; };
D &r(D &d) { return d; } const D &cr(const D &d) { return d; }
int main() { T t{mk, {mk, mk}, &D::operator()}; T *q = &t; D d(1); auto l = [](int k) { return D(k); };
  for (int k = 0; k < 2; k++, t.f(k)) printf("a%d ", k); printf("\n"); for (int k = 0; k < 2; k++, d(k + 10)) printf("b%d ", k); printf("\n");
  for (int k = 0; k < 2; l(20 + k++)) printf("c%d ", k); printf("\n"); for (int k = 0; k++ < 2; d[k]) printf("d%d ", k); printf("\n"); for (int k = 0; k++ < 2; ++d) printf("e%d ", k); printf("\n");
  for (int k = 0; k++ < 2; r(d)) printf("f%d ", k); printf("\n"); for (int k = 0; k++ < 2; cr(D(k))) printf("g%d ", k); printf("\n"); for (int k = 0; k++ < 2; (void)mk(k)) printf("h%d ", k); printf("\n");
  for (int k = 0; k < 2; (k % 2 ? mk(k) : mk(k + 5)), k++) printf("i%d ", k); printf("\n"); 
  q->f(30); printf("k\n"); q->t[1](31); printf("l\n"); (*q->t)(32); printf("m\n"); (d.*t.m)(33); printf("n\n"); (&d->*q->m)(34); printf("o\n"); (*t.f)(35), q->f(36); printf("p\n"); return 0; }
