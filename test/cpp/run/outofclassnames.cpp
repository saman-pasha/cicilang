// The names of a member defined out of its class, looked up in its class (1.6.63): a nested class, an alias and a
// nested enumeration in a method's body, its result and its parameters, a constructor's and a destructor's bodies
#include <cstdio>
int g = 0;
struct O {
  struct N { int a; };
  using I = int;
  enum Kind { Small = 3, Big = 30 };
  static int h();
  int f(N *p);
  N make(I v);
  static Kind kind(I v);
  O();
  ~O();
  int k;
};
int O::h() { N n{1}; I i = 2; return n.a + i; }
int O::f(N *p) { return p->a + k; }
O::N O::make(I v) { N n{v * 2}; return n; }
O::Kind O::kind(I v) { return v > 10 ? Big : Small; }
O::O() { N n{5}; k = n.a; }
O::~O() { N n{6}; g += n.a + k; }
namespace ns {
  struct P { struct Q { int q; }; int get(); int v = 7; };
  int P::get() { Q x{v}; return x.q * 2; }
}
int main() {
  {
    O o;
    O::N n{2};
    std::printf("%d %d %d %d %d\n", O::h(), o.f(&n), o.make(8).a, (int)O::kind(4), (int)O::kind(40));
    ns::P p;
    std::printf("%d\n", p.get());
  }
  std::printf("%d\n", g);
  return 0;
}
