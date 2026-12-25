extern "C" int printf(const char *, ...);
template <int N> struct T { int a[N]; int s() { return sizeof(a); } };
template <class A, int N> struct Q { A a[N]; };
struct B { static const int bk = 4; typedef short bt; };
int g = 1000;
struct D : B {
  static const int ow = 3; static int g;
  struct In { T<bk> v; Q<bt, ow> w; int f() { return g + sizeof(v) + sizeof(w); } struct Deep { T<ow + bk> d; int h() { return g + sizeof d; } } dd; };
  In i; T<ow> j;
  int m() { return i.f() + i.dd.h() + j.s(); }
};
int D::g = 7;
int main() { D d; printf("%d %d %d\n", d.m(), d.i.f(), d.i.dd.h()); return 0; }
