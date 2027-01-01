extern "C" int printf(const char *, ...);
struct Base { virtual int vf() const { return 1; } int d = 5; long e = 50; virtual ~Base() {} };
struct Mid : virtual Base { int m = 3; };
struct Oth : virtual Base { int vf() const override { return 2; } long d = 6; struct S { int q = 4; }; static int st() { return 8; } };
struct Bot : Mid, Oth { };
struct Left : Mid { int z = 1; };
struct Last : Left, Oth { int vf() const override { return d + Mid::d; } };
struct B2 { virtual int f() const { return 1; } int d = 5; }; struct M2 : virtual B2 {}; struct O2 : virtual B2 { int f() const override { return 2; } }; struct T2 : M2, O2 {};
int two() { T2 t; int (T2::*q)() const = &T2::f; return (t.*q)(); }
template <class T> auto rd(T &t, decltype(&T::d) p) { return t.*p; }
int main() {
  Bot b;
  int (Bot::*q)() const = &Bot::vf;
  int (Oth::*r)() const = &Bot::vf;
  long Bot::*pd = &Bot::d;
  long Oth::*po = &Bot::d;
  int Bot::*pm = &Bot::m;
  auto pa = &Bot::d;
  printf("%d %d %ld %ld %d %d %ld\n", (b.*q)(), (b.*r)(), b.*pd, b.*po, b.*pm, int(sizeof(b.*pa)), rd(b, &Oth::d));
  printf("%d\n", two());
  Last l; Oth &o = l;
  printf("%d %d %ld %d\n", l.vf(), (o.*r)(), l.d, l.Mid::d);
  printf("%d %d %ld\n", Bot::st(), Bot::S().q, b.e);
  Bot *pb = &b; pb->d = 9; b.Base::d = 11;
  printf("%ld %d %ld\n", pb->*pd, b.Base::d, b.Oth::d);
  return 0;
}
