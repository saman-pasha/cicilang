// C++'S CONVERSIONS OF AN INITIALIZATION (1.6.113; [expr.new]/24, [dcl.init]/17.6, [over.match.copy], [dcl.type.class.deduct]): a
// new-expression's arguments take the conversions and the copies that a local's take, a global is constructed through its argument's
// conversion function and from a cast to its own class, and a copy-initialization takes the value's conversion function where no
// constructor takes the value by a standard conversion -- each as clang++ builds it.
#include <cstdio>
#include <new>
struct T { int v; operator int() const { return v * 2; } };
struct B { int x; B(int a) : x(a) {} };
struct V { int a; V(int x) : a(x) {} V(const V &o) : a(o.a + 100) { std::printf("copy %d\n", o.a); } ~V() { std::printf("dtor %d\n", a); } };
struct W { int x; W(V v) : x(v.a) { v.a = 7; } };
template <class X> struct Box { X x; Box(X a) : x(a) {} };
struct Plain { int x; Plain(int a) : x(a) {} };
struct Conv { int k = 5; operator Plain() const { return Plain(k); } };
T t{21};
B gq(t);
B gr = B(t);
Box gw = Box(5);
Box gv = Box<long>(6);
auto gu = Box(7);
Box gb = Box{9};
Conv gc;
Plain g1 = Conv{};
Plain g2 = gc;
int main() {
  B *p = new B(t);
  alignas(B) char buf[sizeof(B)];
  B *q = new (buf) B(t);
  std::printf("%d %d %d %d\n", gq.x, gr.x, p->x, q->x);
  delete p;
  V v(5);
  W *w = new W(v);
  std::printf("%d %d\n", w->x, v.a);
  delete w;
  std::printf("%d %ld %d %d %zu\n", gw.x, gv.x, gu.x, gb.x, sizeof(gv));
  Plain l1 = Conv{};
  Conv c;
  Plain l2 = c;
  Plain l3(Conv{});
  Plain *l4 = new Plain(c);
  std::printf("%d %d %d %d %d %d\n", g1.x, g2.x, l1.x, l2.x, l3.x, l4->x);
  delete l4;
  return 0;
}
