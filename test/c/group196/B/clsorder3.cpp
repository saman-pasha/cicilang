/* ... of each kind of member (1.6.196) */
#include <stdio.h>
namespace n {
template <class T> struct TT { int tm = 1.5; static const int tk = 2.5; void f() { signed char c = 300; } T t; };
struct A {
  int m = 2.5;
  A() : m(3) { signed char c = 303; }
  A(int k, signed char d = 304) : m{k} { m = 4.5; }
  static constexpr signed char k = 301;
  void f(int q = 5.5);
  struct In { int im = 6.5; static const int ik = 7.5; void g() { signed char c = 305; } };
  enum { e1 = 3 };
  int arr[2] = {1, 2};
  void h() const { "abc"; printf("%d\n", "x"); if (m == 3) return; }
  static const int k3 = 8.5;
  friend void ff(A &a) { signed char c = 306; }
  int bf : 3;
  int last = 9.5;
};
inline void A::f(int q) { signed char c = 307; }
}
class B : public n::A { int z = 1.5; public: B() {} static const int zk = 2.5; };
struct C *cp;
struct D f(struct D *);
union U { int a; float b; void g() { signed char c = 308; } static const int uk = 3.5; };
int main() { signed char c = 309; n::A a; B b; U u; return a.last; }
