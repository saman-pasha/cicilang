// what takes a virtual base as its primary, in the order of the bases as written, and where it lies when the taker itself moves
extern "C" int printf(const char *, ...);
#define AT(T, B) { T o; T *p = &o; B *q = p; printf(#T "/" #B " %d %d\n", (int)((char *)q - (char *)p), q->f()); }
struct D0 { int d = 7; };
struct A { virtual int f() { return 1; } };
struct B : virtual D0, virtual A { int b0 = 20, b1 = 21; };
struct C : B, D0 { int c = 40; };
struct D : virtual D0, virtual C { virtual int g() { return 106; } };
struct E : D0, virtual A, virtual D { int e = 70; };             // A at D's place, E's own, and not at B's in C
struct F : virtual A { int m = 5; };
struct G : virtual A { virtual int g() { return 9; } };
struct H : virtual A, virtual F, virtual G { virtual int h() { return 3; } };   // A at F's place, though G is H's primary
struct I : virtual A, virtual F { };                             // A is I's own primary, F takes it not
struct J { };
struct K : virtual J, G { };
struct L : virtual K { int l0 = 50, l1 = 51; int f() override { return l1; } };  // A inside K, which is a pointer alone
struct M : L { int m = 6; };
int main() {
  AT(E, A) AT(H, A) AT(I, A) AT(L, A) AT(M, A)
  { H o; F *f = &o; G *g = &o; printf("%d %d %d %d\n", (int)((char *)f - (char *)&o), (int)((char *)g - (char *)&o), f->m, g->g() + o.h()); }
  { E o; C *c = &o; D *d = &o; printf("%d %d %d %d %d\n", (int)((char *)c - (char *)&o), (int)((char *)d - (char *)&o), c->c, c->b1, d->g()); }
  printf("%d %d %d %d %d\n", (int)sizeof(E), (int)sizeof(H), (int)sizeof(I), (int)sizeof(L), (int)sizeof(M));
  return 0;
}
