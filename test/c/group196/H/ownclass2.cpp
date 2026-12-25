// a growing array class over an own pointer, its elements moved, copied and swapped (1.6.214)
#include <cstdio>
#include <stdexcept>
#include <utility>
template <class T> class Vec { own T *d; size_t n, c;
  void grow() { size_t k = c ? c * 2 : 4; own T *e = new T[k]; for (size_t i = 0; i < n; i++) e[i] = std::move(d[i]); delete[] d; d = move(e); c = k; }
public: Vec() : d(nullptr), n(0), c(0) {} Vec(const Vec &o) : d(o.n ? new T[o.n] : nullptr), n(o.n), c(o.n) { for (size_t i = 0; i < n; i++) d[i] = o.d[i]; } Vec(Vec &&o) noexcept : d(move(o.d)), n(o.n), c(o.c) { o.d = nullptr; o.n = o.c = 0; } ~Vec() { delete[] d; }
  Vec &operator=(Vec o) noexcept { own T *t = move(d); d = move(o.d); o.d = move(t); std::swap(n, o.n); std::swap(c, o.c); return *this; }
  void push(T v) { if (n == c) grow(); d[n++] = std::move(v); } T &at(size_t i) { if (i >= n) throw std::out_of_range("Vec::at"); return d[i]; } const T &operator[](size_t i) const { return d[i]; } size_t size() const { return n; } T *begin() tie this { return d; } T *end() tie this { return d + n; } };
struct Pt { int x, y; };
int main() { Vec<int> v; for (int i = 0; i < 10; i++) v.push(i * i); int s = 0; for (int x : v) s += x; std::printf("%d %zu\n", s, v.size()); Vec<Pt> p; p.push({1, 2}); p.push(Pt{3, 4}); Vec<Pt> q = p; q.at(0).x = 9; std::printf("%d %d %d\n", p[0].x, q[0].x, q[1].y); try { q.at(7); } catch (const std::exception &e) { std::printf("%s\n", e.what()); } Vec<int> w = std::move(v); std::printf("%zu %zu %d\n", v.size(), w.size(), *w.begin() + w[3]); v = w; std::printf("%zu\n", v.size()); return 0; }
