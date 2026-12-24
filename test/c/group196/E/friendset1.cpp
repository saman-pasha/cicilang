extern "C" int printf(const char *, ...);
#include <vector>
#include <string>
#include <algorithm>
namespace n { template <class T> struct B { int n; friend int fr(const B &b) { return b.n + sizeof(T); } friend void swap(B &a, B &b) { std::swap(a.n, b.n); a.n += 100; } template <class U> friend int tf(const B &, U) { return sizeof(U); } friend std::string to_string(const B &b) { return "B" + std::to_string(b.n); } }; int fr(int x) { return -x; } int use() { return fr(3); } }
int fr(double) { return 100; } int (*pf)(double) = fr; int (*pg)(double) = &fr;
struct L { int v; struct It { int i; friend bool same(It a, It b) { return a.i == b.i; } friend int operator-(It a, It b) { return a.i - b.i; } }; struct Ct { int i; friend bool same(Ct a, Ct b) { return a.i != b.i; } }; };
int main() {
  n::B<int> a{1}, c{2}; n::B<char> b{3}, d{4}; using std::swap; swap(a, c); swap(b, d); int i = 1, j = 2; swap(i, j);
  printf("%d %d %d %d %d %d %d\n", a.n, c.n, b.n, d.n, i, fr(a), fr(b)); printf("%d %d %d %d %d\n", fr(1.0), n::use(), n::fr(4), pf(1), pg(2));
  printf("%s %s %d %d\n", to_string(a).c_str(), to_string(b).c_str(), tf(a, 'a'), tf(b, 1L)); L::It x{5}, y{3}; L::Ct u{5}, w{3}; printf("%d %d %d\n", same(x, y), same(u, w), x - y);
}
