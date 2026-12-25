#include <memory>
struct Q { Q(); Q(Q &&); int k; }; struct R { std::unique_ptr<int> u; };
void f(std::unique_ptr<int> p); void g(Q q); void h(R r); struct M { void m(Q q); static void s(std::unique_ptr<int>); M(Q q); M(int, Q); };
int main() {
  std::unique_ptr<int> a(new int(3)); Q q; R r;
  f(a);
  g(q);
  h(r);
  M m(3, q);
  m.m(q);
  M::s(a);
  M m2(q);
}
