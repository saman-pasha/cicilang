// a block's class uses the statics, the enumerators and the types of the class of its member function, a nested one the type of a member in an operand that is not evaluated, a default argument a base's static function
#include <stdio.h>
struct Base { static int bs(int a = 3) { return a * 2; } };
struct A : Base {
  static int s; static int t() { return 5; } enum { E1 = 4 }; typedef int T; static const int c = 3; char buf[8]; int m;
  int g() { struct L { T f() { return s + t() + E1 + bs(1); } int z = s; int ar[c]; }; L l; return l.f() + l.z + (int)(sizeof(l.ar) / sizeof(int)); }
  int h(int b = bs() + bs(2)) { return b; }
  static int k(int b = bs(5)) { return b; }
  struct N { int size() { return sizeof(m) + sizeof(buf) + sizeof(buf[0]); } decltype(m) twice(int q) { decltype(m) z = q; return z * 2; } static int st() { return sizeof(buf); } };
};
int A::s = 7;
template <class U> struct W { static U w; U g() { struct L { U f() { return w; } }; L l; return l.f(); } };
template <class U> U W<U>::w = 9;
struct D { int k0 = 4; int k1 = k0 + A::k(); int k2; D() : k2(k1 + 1) { } D(int) : k0(1), k2(0) { } };
int dflt(A::N n = A::N(), int z = A::N().size(), const char *p = "ab", int k = D().k2) { return n.size() + z + p[1] + k; }
int main() { A a; printf("%d %d %d %d\n", a.g(), a.h(), a.h(1), A::k()); A::N n; printf("%d %d %d\n", n.size(), n.twice(4), A::N::st()); W<int> w; printf("%d %d\n", w.g(), dflt()); D d, e(1); printf("%d %d %d %d\n", d.k1, d.k2, e.k1, e.k2); return 0; }
