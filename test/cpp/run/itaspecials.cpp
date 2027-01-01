// the program's constructors, destructors, operators and conversion functions by clang++'s Itanium names (1.6.147):
// declarations with asm labels name the symbols that clang++ gives them -- the implicit default, copy and move
// constructors, the base object's constructor and destructor, a member operator, conversion functions to a typedef's
// type and to a member typedef's, a free unary and binary operator and a literal operator --, so a definition by
// another name is an undefined symbol at the link; a class with a virtual base has a base object's constructor of its
// own, not an alias; the deleting destructor is the table's, which test/cpp/link/specials_helper.cpp's names
#include <cstdio>
#include <utility>
struct M { int v; M(int k) : v(k) {} M(const M &o) : v(o.v + 1) {} M(M &&o) : v(o.v + 2) {} };
struct I { M m{3}; };
struct P { int x; P(int v) : x(v) {} ~P() { std::printf("~P %d\n", x); } P &operator+=(int k) { x += k; return *this; } operator int() const { return x * 10; } };
struct PD : P { PD() : P(4) {} };
int operator-(const P &a) { return -a.x; }
int operator*(const P &a, const P &b) { return a.x * b.x; }
int operator""_p(unsigned long long k) { return (int)k + 100; }
struct V { int n = 5; virtual ~V() { std::printf("~V %d\n", n); } };
typedef long Len;
struct L2 { operator Len() const { return 77; } };
struct L3 { typedef short S; operator S() const { return 5; } };
struct VA { int a = 1; };
struct VD : virtual VA { int d = 2; VD() {} };
extern "C" void c_i_default(I *) __asm__("_ZN1IC1Ev");
extern "C" void c_i_copy(I *, const I *) __asm__("_ZN1IC1ERKS_");
extern "C" void c_i_move(I *, I *) __asm__("_ZN1IC1EOS_");
extern "C" void c_p_ctor2(P *, int) __asm__("_ZN1PC2Ei");
extern "C" void c_p_dtor2(P *) __asm__("_ZN1PD2Ev");
extern "C" P *c_p_add(P *, int) __asm__("_ZN1PpLEi");
extern "C" int c_p_int(const P *) __asm__("_ZNK1PcviEv");
extern "C" int c_neg(const P *) __asm__("_ZngRK1P");
extern "C" int c_mul(const P *, const P *) __asm__("_ZmlRK1PS1_");
extern "C" int c_lit(unsigned long long) __asm__("_Zli2_py");
extern "C" long c_len(const L2 *) __asm__("_ZNK2L2cvlEv");
extern "C" short c_l3(const L3 *) __asm__("_ZNK2L3cvsEv");
extern "C" void c_vd_c1(void) __asm__("_ZN2VDC1Ev");
extern "C" void c_vd_c2(void) __asm__("_ZN2VDC2Ev");
int main() {
    I a; I b = a; I c = std::move(a);
    std::printf("%d %d %d\n", a.m.v, b.m.v, c.m.v);
    I d, e, f; c_i_default(&d); c_i_copy(&e, &d); c_i_move(&f, &d);
    std::printf("%d %d %d\n", d.m.v, e.m.v, f.m.v);
    { PD pd; P p(2); p += 1; int i = p; std::printf("%d %d %d %d %d %d\n", pd.x, i, -p, p * pd, 7_p, (int)p); }
    { P q(0); c_p_dtor2(&q); c_p_ctor2(&q, 6); c_p_add(&q, 3); std::printf("%d %d %d %d\n", c_p_int(&q), c_neg(&q), c_mul(&q, &q), c_lit(8)); }
    V *v = new V; v->n = 9; delete v;
    { L2 l; L3 l3; VD vd; long n = l; short s = l3; std::printf("%ld %ld %d %d %d %d\n", n, c_len(&l), s, c_l3(&l3), vd.a + vd.d, (int)((void *)&c_vd_c1 != (void *)&c_vd_c2)); }
    delete new V;
    return 0;
}
