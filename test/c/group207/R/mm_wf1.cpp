#include <cstdio>
#include <vector>
template <class T> struct Vec {
  std::vector<T> p; Vec() {} virtual ~Vec() { std::printf("~V%d ", (int)p.size()); }
  virtual int k() const { return p.size() ? p[0].v() : 0; } T first() const { return p[0]; } operator int() const { return p[0].v() + 1; }
  friend int tot(const Vec<T> &o) { int r = 0; for (size_t i = 0; i < o.p.size(); i++) r += o.p[i].v(); return r; }
  friend bool operator==(const Vec &a, const Vec &b) { return a.p.size() == b.p.size() && a.p[0].v() == b.p[0].v(); }
};
template <class T> struct Sub : Vec<T> { int k() const override { return Vec<T>::k() * 2 + (int)sizeof(T); } friend int two(const Sub &s) { return s.p[0].v() * 2; } };
class Ch;
class Str { public: Vec<Ch> m; Sub<Ch> s; int go(); Str(); ~Str(); };
class Ch { public: int c; Ch(int c) : c(c) {} int v() const { return c; } ~Ch() { std::printf("~%d ", c); } };
Str::Str() { m.p.reserve(4); s.p.reserve(4); m.p.emplace_back(3); m.p.emplace_back(4); s.p.emplace_back(5); }
Str::~Str() { std::printf("Str "); }
int Str::go() { Vec<Ch> *q = &s; return tot(m) * 100000 + m.k() * 10000 + (int)m * 1000 + q->k() * 10 + two(s) + (m == m) + (m == s); }
int main() { Str s; std::printf("%d\n", s.go()); }
