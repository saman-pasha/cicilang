// what the statement rules of 1.6.76 keep in C++: a const member function on a const object, a non-const one on another, a
// mutable member, an abstract class through a pointer and a reference and its concrete derived object, a scoped
// enumeration's cases, delete of a pointer and of an array, a bool assigned, negated and or-ed, an auto result that each
// return deduces alike, a lambda's two returns of one type, names declared again in an inner block
#include <cstdio>
struct A { virtual int f() const = 0; virtual ~A() {} };
struct D : A { int f() const override { return 4; } };
struct S { int v; mutable int m; int get() const { return v; } void set(int x) { v = x; } void bump() const { m++; } };
enum class K { X, Y };
static int use(const A &a) { return a.f(); }
static int kase(K k) { switch (k) { case K::X: return 1; case K::Y: return 2; } return 0; }
auto pick(int x) { if (x) return x + 1; return x * 2; }
auto same(const int c, int x) { if (x) return c; return x; }
int main() {
  const S c{3, 0};
  S s{1, 0};
  s.set(2);
  c.bump();
  D d;
  A *pa = &d;
  int *p = new int(5);
  int *arr = new int[3];
  arr[0] = 6;
  int got = *p + arr[0];
  delete p;
  delete[] arr;
  bool b = false;
  b = !b;
  b |= false;
  int n = 1;
  { int n = 2; got += n; }
  auto twice = [](int x) { if (x) return 1; return 2; };
  std::printf("%d %d %d %d %d\n", c.get(), s.get(), c.m, pa->f(), use(d));
  std::printf("%d %d %d %d %d %d %d %d\n", got, (int)b, pick(1), pick(0), same(5, 0), twice(0), kase(K::Y), n);
  return 0;
}
