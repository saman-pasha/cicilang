extern "C" int printf(const char *, ...);
struct A { int a = 1; int fa() { return a; } }; struct B { int b = 2; int fb() { return b; } }; struct P0 { long q = 9; };
struct C : A, B { int c = 3; int fc() { return c + b; } }; struct E : P0, C { int e = 6; int fe() { return e; } };
int main() {
  C x; E y; B &bx = x; C &cy = y;
  int C::*pc = &C::c; int (C::*fc)() = &C::fc;
  int B::*pb = static_cast<int B::*>(pc); int (B::*fb)() = static_cast<int (B::*)()>(fc);
  printf("%d %d\n", bx.*pb, (bx.*fb)());
  int E::*pe = &E::e; int C::*qc = (int C::*)pe; int (E::*fe)() = &E::fe; int (C::*gc)() = static_cast<int (C::*)()>(fe);
  printf("%d %d\n", cy.*qc, (cy.*gc)());
  int C::*nul = nullptr; int B::*nb = static_cast<int B::*>(nul); printf("%d\n", nb == nullptr);
  B &by = y; int B::*rb = static_cast<int B::*>(static_cast<int C::*>(pe)); printf("%d\n", by.*rb);
  int B::*k = static_cast<int B::*>(&C::c); printf("%d\n", bx.*k);
  int A::*ra = reinterpret_cast<int A::*>(&B::b); printf("%d\n", static_cast<A &>(x).*ra);
  extern int more(); more(); return 0;
}
int (C::*z0)() = 0; int C::*z1 = 0;
struct V1 { virtual int f() { return 1; } virtual ~V1() {} }; struct V2 : A, V1 { int f() override { return 20 + a; } int g() { return 30 + a; } };
int C::*z2 = reinterpret_cast<int C::*>(&B::b); int B::*z3 = static_cast<int B::*>(&C::c);
struct X1 { int v = 71; }; struct Y1 { int v = 72; }; struct W1 : X1, Y1 {}; struct Z1 : W1 { using Y1::v; };
template <class K> int size_of(int K::*) { return int(sizeof(K)); }
int again() { C x; int C::*y1 = reinterpret_cast<int C::*>(&B::b); int B::*y2 = &B::b; int C::*y3 = reinterpret_cast<int C::*>(y2), C::*y4 = y2; printf("%d %d %d\n", x.*y1, x.*y3, x.*y4); Z1 z; int Z1::*p = &Z1::v; return printf("%d %d %d %d %d\n", x.*z2, x.*z3, z.*p, z.v, size_of(&Z1::v)); }
int more() { again(); V2 v; V1 &r = v; int (V1::*p)() = static_cast<int (V1::*)()>(&V2::g); int (V2::*q)() = static_cast<int (V2::*)()>(&V1::f); int (V1::*s)() = (int (V1::*)())&V2::f; return printf("%d %d %d %d %d\n", (r.*p)(), (v.*q)(), (r.*s)(), z0 == nullptr, z1 == nullptr); }
