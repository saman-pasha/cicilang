#include <cstdio>
#include <cstdlib>
#include <vector.pl>
#include <optional.pl>
#include <string.pl>
#include <map.pl>
#include <array.pl>
template <class T, int N = 4> class ring {
  array<T, N> a;
  int head = 0, n = 0;
public:
  static int made;
  ring() { made++; }
  explicit ring(T first) : n{1} { a[0] = first; made++; }
  bool put(T x);
  optional<T> take();
  int size() const { return n; }
  static int room() { return N; }
};
template <class T, int N> int ring<T, N>::made = 0;
template <class T, int N> bool ring<T, N>::put(T x) { if (n == N) return false; a[(head + n++) % N] = x; return true; }
template <class U, int K> optional<U> ring<U, K>::take() { optional<U> r; if (n == 0) return r; r = a[head]; head = (head + 1) % K; n--; return r; }
template <class T> using list_of = vector<T>;
template <class K, class V = vector<K>> struct table { map<K, V> m; int n() const { return (int)len(m); } };
template <class T> struct base { vector<T> v; void put(T x) { push(v, x); } int total() const { int t = 0; for (T x : v) t += (int)x; return t; } };
struct derived : base<int> { int twice() const { return 2 * total(); } };
template <class T> struct pairof { base<T> a, b; pairof<T> *next = nullptr; int both() const { return a.total() + b.total(); } };
template <class T> int show(const base<T> &b) { return b.total() + 1000; }
template <> struct base<char> { string s; void put(char c) { s += c; } int total() const { return -1; } };
typedef int id;
template struct base<long>; extern template class ring<short, 3>;
int main() {
  ring<int> r(5); ring<double, 2> q;
  printf("%d %d %d\n", r.put(6), r.put(7), r.size());
  optional<int> x = r.take(); printf("%d %d %d\n", *x, r.size(), ring<int>::room());
  q.put(1.5); q.put(2.5); printf("%d %d %d\n", q.put(3.5), ring<double, 2>::room(), ring<int>::made);
  list_of<int> l = [1, 2, 3]; vector<int> m = [4]; push(m, l[2]); l = move(m); printf("%zu\n", len(l));
  table<int> t; printf("%d\n", t.n());
  derived d; d.put(3); d.put(4); printf("%d %d\n", d.twice(), show(d));
  base<id> b; b.put(9); base<int> *pb = &b; printf("%d %d\n", pb->total(), show(b));
  pairof<double> p; p.a.put(1.5); p.b.put(2.5); printf("%d\n", p.both());
  base<char> c; c.put('x'); c.put('y'); printf("%s %d\n", c_str(c.s), c.total());
  table<string> *h = new table<string>; string w = "w"; printf("%d\n", h->n()); delete h;
  printf("%d\n", ring<int>(8).size());
  return 0;
}
