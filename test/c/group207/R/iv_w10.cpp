struct A {
  int f() { return B::v; }
  int g() { return B::s(); }
  int j() { return sizeof(B); }
  int k() { return (int)E::X; }
  int n() { return C::q; }
  struct C { static int q; };
};
int f0() { return B::v; }
struct B { static int v; static int s() { return 1; } };
enum class E { X };
int f1() { return B::v; }
int g(int n) {
  goto l;
  if constexpr (true) { l: ; }
  return 1;
}
int h(int n) {
  if constexpr (sizeof(int) == 4) {
    goto in;
    n++;
  in:
    n++;
  } else {
  out:
    n--;
  }
  if (n) goto out;
  return n;
}
int i(int n) {
  switch (n) {
    if constexpr (true) { case 1: return 2; }
    default: return 3;
  }
}
struct P { void f(); int h; static int k; void m(int); };
struct Q { friend void P::g(); friend void P::f();
  friend void P::f(int);
  friend void P::m(int); };
namespace n { void p(); }
struct R { friend void n::p();
  friend void n::q(); };
int main() { }
