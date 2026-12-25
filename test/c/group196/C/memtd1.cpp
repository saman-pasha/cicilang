// 1.6.214: a class's typedef that defines a class, a union, an enumeration by a name
extern "C" int printf(const char *, ...);
struct A { typedef struct In { int k; int g() const { return k; } } I, *PI; typedef enum Kd { ka = 3, kb } K; typedef union Un { int i; float f; } U; typedef class Cl { public: Cl(int v) : v(v) { } int v; } C; typedef struct Self { Self *n; int v; } Self; typedef const struct Cn { int c; } CC; I i{ 4 }; Kd k = kb; Un u; int m(In *p) { return p->k + i.g(); } };
template <class T> struct B { typedef struct Nd { T v; Nd *n; } Nd, *P; Nd h; P first() { return &h; } }; int A_(const A::In &r) { return r.k; }
int main() { A a; a.u.i = 7; A::In x = { 1 }; A::I y = x; A::PI p = &y; A::Kd k = A::ka; A::Cl c(8); A::Self s = { nullptr, 9 }; s.n = &s; A::Cn cn = { 2 }; A::CC &cr = cn; B<int> b; b.h = { 5, nullptr }; B<long>::Nd q = { 6, nullptr }; printf("%d %d %d %d %d %d %d %d\n", a.m(p), A_(x), k, a.k, c.v, s.n->v, cr.c, b.first()->v + (int)q.v); return 0; }
