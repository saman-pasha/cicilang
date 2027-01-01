// the const member calls that clang++ takes: a typedef's and an alias's const object calling a const member function,
// the const overload that a const object and a const member choose, a template's const member and the library's pair
// whose first element is const (1.6.83)
#include <cstdio>
#include <utility>
#include <map>
struct S { int v; int f() { return 1; } int f() const { return 2; } int g() const { return v; } };
using CS = const S;
typedef const S CS2;
struct T { const S m; S n; int h() { return m.f() * 10 + n.f(); } };
template <class X> struct W { const X x; X y; };
int main() {
  CS a{7}; CS2 b{8}; S c{9};
  T t{{3}, {4}}; W<S> w{{5}, {6}};
  std::pair<const S, int> p{S{1}, 2};
  std::map<int, const S> mp; mp.emplace(1, S{11});
  const CS &r = c;
  std::printf("%d %d %d %d %d %d\n", a.g(), a.f(), b.f(), c.f(), r.f(), t.h());
  std::printf("%d %d %d %d %d %d\n", t.m.f(), t.n.f(), w.x.f(), w.y.f(), p.first.f(), mp.at(1).f());
  return 0;
}
