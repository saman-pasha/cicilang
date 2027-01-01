extern "C" int printf(const char *, ...);
struct Z { const int q; int w; }; struct Zd { const int q = 4; int w; }; struct R { int &r; }; union U { const int q; int k; }; int gi = 9;
struct A { Z z{1, 2}; Zd d; U u; A() { } A(int) : z{3, 4}, u{} {} };
struct B { R r; Z z; Zd ds[2]; B() : r{gi}, z{5, 6} {} B(int a) : r({gi}), z({a, 1}) {} };
struct C : Zd { C() {} C(int) : Zd() {} };
struct D : Z { D() : Z{7, 8} {} };
struct E { const Z z = {1, 2}; const R r{gi}; E() {} };
struct I { I(int k) : v(k) {} int v; }; struct J : I { using I::I; const int c = 3; Z z{4, 5}; Zd d; int *p; };
template <class T> struct H { T t; H(const T &x) : t(x) {} };
int main() { A a, a2(1); B b, b2(8); C c, c2(1); D d; E e; J j(6); H<Z> h(Z{1, 9});
  printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", a.z.w, a2.z.w, a.d.q, b.r.r, b.z.w, b2.z.q, b.ds[1].q, c.q, c2.q, d.w, e.r.r + e.z.w, j.v + j.c + j.z.w + j.d.q + h.t.w); return 0; }
