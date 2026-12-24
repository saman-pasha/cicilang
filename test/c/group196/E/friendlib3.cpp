// a hidden friend of a library function template's name (1.6.214)
#include <cstdio>
#include <utility>
#include <algorithm>
#include <vector>
namespace n { class R { int n; public: explicit R(int c) : n(c) {} friend void swap(R &a, R &b) { std::printf("s "); std::swap(a.n, b.n); } int size() const { return n; } }; }
struct V { int x; friend int max(const V &a, const V &b) { return 77; } friend int distance(V a, V b) { return 55; } friend bool operator<(const V &a, const V &b) { return a.x < b.x; } friend void swap(V &a, V &b) { std::printf("vs "); int t = a.x; a.x = b.x; b.x = t; } };
template <class T> class Ring { std::vector<T> b; int n; public: explicit Ring(int c) : b(c), n(c) {} Ring(const Ring &) = default; Ring &operator=(Ring o) { swap(*this, o); return *this; } friend void swap(Ring &a, Ring &b) { std::printf("rs "); std::swap(a.b, b.b); std::swap(a.n, b.n); } int size() const { return (int) b.size() * 10 + n; } };
int main() {
  n::R r(3), q(4); swap(r, q); std::printf("%d %d|\n", r.size(), q.size()); using std::swap; swap(r, q); int a = 1, b = 2; swap(a, b); std::printf("%d %d|\n", a, b);
  V v{ 1 }, w{ 2 }; std::printf("%d %d %d %d\n", max(v, w), distance(v, w), std::max(v, w).x, std::max(3, 4)); std::vector<V> vs{ { 3 }, { 1 }, { 2 } }; std::reverse(vs.begin(), vs.end()); std::printf("%d %d\n", vs[0].x, vs[2].x);
  Ring<int> x(3), y(4); x = y; std::printf("%d|", x.size()); x = Ring<int>(5); std::printf("%d|", x.size()); swap(x, y); std::printf("%d %d\n", x.size(), y.size()); }
