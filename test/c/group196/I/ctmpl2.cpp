#include <cstdio>
#include <cstdlib>
#include <vector.pl>
#include <string.pl>
#include <optional.pl>
#include "ctmpl2.h"
template <class T> class bag {
  vector<T> items;
public:
  using value_type = T;
  static constexpr int step = 2;
  enum kind { small, large };
  bag() = default;
  bag(const bag &o) : items(clone(o.items)) {}
  bag &operator=(const bag &o) { if (this != &o) items = clone(o.items); return *this; }
  ~bag() { gone++; }
  static int gone;
  bag &add(T x);
  T &operator[](size_t i) { return items[i]; }
  const T &operator[](size_t i) const { return items[i]; }
  bool operator==(const bag<T> &o) const { return items == o.items; }
  size_t size() const { return len(items); }
  kind what() const { return size() > step ? large : small; }
  template <class F> void each(F f) const { for (size_t i = 0; i < len(items); i++) f(items[i]); }
  friend int peek(const bag &b) { return (int)len(b.items) * 100; }
};
template <class T> int bag<T>::gone = 0;
template <class T> bag<T> &bag<T>::add(T x) { push(items, x); return *this; }
using ints = bag<int>;
template <class T> typename bag<T>::value_type sum(const bag<T> &b) { typename bag<T>::value_type t = 0; for (size_t i = 0; i < b.size(); i++) t += b[i]; return t; }
static bag<int> twice(const bag<int> &b) { bag<int> r; r = b; return r; }
struct holder { int k; ints i; };
template <class T> struct box { T v; int k = 2; size_t n() const { return len(v); } };
template <class T> struct late { vector<T> v; int first() const; };
static int early(const late<int> &l) { return l.first(); }
template <class T> int late<T>::first() const { return (int)v[0]; }
int main() {
  {
    ints a; a.add(1).add(2).add(3); ints b = a; b[0] = 9; bag<int> c; c = b;
    printf("%d %d %d %zu\n", a[0], b[0], c == b, a.size());
    printf("%d %d %d\n", a.what() == ints::large, ints::step, peek(a));
    bag<int> t = twice(a); printf("%d %d\n", sum(t), sum(a));
    int n = 0; t.each([&](int x) { n += x; }); printf("%d\n", n);
    holder h; h.i.add(4); bag<double> d; d.add(1.5); printf("%.1f %d\n", sum(d), sum(h.i));
    bag<int> two[2]; two[1].add(6); printf("%zu %zu\n", two[0].size(), two[1].size());
    keep<string> k; string s = "ab"; k.put(s); printf("%s %d\n", c_str(k.get()), k.n);
    bag<bag<int>*> ps; ps.add(&a); printf("%zu\n", ps[0]->size());
    printf("%zu\n", sizeof(bag<int>) / sizeof(vector<int>));
  }
  printf("%d %d\n", ints::gone, bag<double>::gone);
  box<vector<int>> bv; push(bv.v, 4); box<vector<int>> *pb = new box<vector<int>>; printf("%zu %zu %d\n", bv.n(), pb->n(), bv.k); delete pb;
  late<int> l; push(l.v, 12); printf("%d\n", early(l));
  return 0;
}
