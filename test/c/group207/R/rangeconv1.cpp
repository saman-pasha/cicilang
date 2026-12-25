// a range-based for whose reference names a class that the elements convert to (1.6.218): a temporary of it for each element, and of a base's the element itself
#include <cstdio>
struct A { int k; };
struct B { int k; B(const A &a) : k(a.k * 10) { std::printf("B%d ", k); } ~B() { std::printf("~B%d ", k); } };
struct D : A { int z; };
struct W { int k; operator B() const { A a = {k + 1}; return B(a); } };
int main() {
  A a[2] = {{1}, {2}}; D d[2]; d[0].k = 5; d[1].k = 6; W w[2] = {{3}, {4}}; long l[2] = {7, 8};
  for (const B &b : a) std::printf("(%d) ", b.k);
  std::puts("");
  for (B b : a) std::printf("[%d] ", b.k);
  std::puts("");
  for (const A &x : d) std::printf("%d %d ", x.k, (int)(&x == &d[0]));
  std::puts("");
  for (const B &b : w) std::printf("(%d) ", b.k);
  std::puts("");
  for (const int &i : l) std::printf("%d ", i);
  for (B &&b : a) std::printf("{%d} ", b.k);
  std::puts("");
}
