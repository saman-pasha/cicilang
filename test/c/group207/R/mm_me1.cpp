extern "C" int printf(const char *, ...);
struct T { int v; T(int v) : v(v) { printf("T%d ", v); } T(const T &o) : v(o.v + 1) { printf("Tc%d ", v); } T(T &&o) : v(o.v) { o.v = 0; printf("Tm%d ", v); } ~T() { printf("~T%d ", v); } };
struct A { T a; A(int x = 1) : a(x) { printf("A%d ", f()); } A(const A &o) : a(o.a) { printf("Ac "); } virtual ~A() { printf("~A "); } virtual int f() { return 1; } };
struct B : virtual A { T b; B(int x = 2) : A(x), b(x + 1) { printf("B%d ", f()); if (x == 13) throw x; } B(const B &) = default; int f() override { return 2; } ~B() { printf("~B%d ", f()); } };
struct C : virtual A { int c = 3; C() : A(77) { printf("C%d ", f()); } int f() override { return 3; } };
struct D : B, C { D(int x) : A(x), B(x + 1), C() { printf("D%d ", f()); } D(const D &o) : A(o), B(o), C(o) { printf("Dc "); } int f() override { return 4; } };
struct E : virtual B { E(int x) : A(x), B(x) { printf("E%d ", f()); } int f() override { return 5; } }; struct E0 : virtual B { int f() override { return 50; } };
struct F : virtual D { T t; F(int x) : A(x), D(x + 1), t(x + 9) { printf("F%d ", f()); } int f() override { return 6; } }; struct G : virtual F, virtual E { G() : A(40), B(41), D(42), F(43), E(44) { printf("G%d ", f()); } int f() override { return 7; } };
struct H : E { int h; H(int x) : A(x), B(x + 1), E(x + 2), h(x) { printf("H%d ", f()); } int f() override { return 8; } }; struct I : virtual H { using H::H; I() : H(5) {} int f() override { return 9; } }; struct J : I { J() : A(65), B(66), H(67) { printf("J "); } int f() override { return 10; } };
struct K : virtual B { T k{31}; K(int x) try : B(x) { } catch (int e) { printf("K%d ", e); } int f() override { return 11; } };
#define P(X) { X; printf("| "); } printf("\n");
int main() { P(B b(1)) P(D d(1)) P(E e(3); E e2 = e; printf("%d %d ", e2.a.v, e2.b.v)) P(E0 e) P(E0 e; E0 f(e); A &a = f; printf("%d ", a.f())) P(F f(5)) P(F f(5); F g = f; printf("%d %d ", g.a.v, g.t.v)) P(G g) P(H h(1)) P(I i) P(J j) P(I i; I k = i; B &b = k; printf("%d %d ", b.a.v, b.f()))
  try { E e(13); } catch (int x) { printf("c%d\n", x); } try { K k(13); } catch (int x) { printf("k%d\n", x); } try { F f(12); } catch (int x) { printf("f%d\n", x); } A *p = new G; printf("%d ", p->f()); delete p; printf("\n"); G *q = new G; E *r = q; printf("%d %d %d\n", r->a.v, (int) (dynamic_cast<A *>(r) == (A *) q), (int) sizeof(G)); delete q; }
