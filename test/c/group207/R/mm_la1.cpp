#include <cstdio>
struct T { int v; T(int v = 0) : v(v) {} T(const T &o) : v(o.v) { std::printf("c%d ", v); } T &operator=(const T &o) { v = o.v; return *this; } T &operator+=(int k) { v += k; return *this; } int operator()(int k) const { return v * k; } };
int g(const T &a, const T &b) { return a.v + b.v; }
int main() { T a(1), b(2), c(3); int i = 4;
  { auto f = [=]() mutable { a = b; return a.v; }; auto g = f; std::puts("1"); }
  { auto f = [=]() mutable { a += i; return i + b.v; }; auto g = f; std::puts("2"); }
  { auto f = [=]() { return g(b, a) + c.v; }; auto g = f; std::puts("3"); }
  { auto f = [=]() { return b(a.v) + c.v; }; auto g = f; std::puts("4"); }
  { auto f = [=]() { if (c.v) return b.v; return a.v; }; auto g = f; std::puts("5"); }
  { auto f = [=, &a]() mutable { a = c; return b.v; }; auto g = f; std::puts("6"); }
  { auto f = [&, b, a]() { return a.v + b.v; }; auto g = f; std::puts("7"); }
  { auto f = [=]() { T x = b; T y(a); return x.v + y.v; }; auto g = f; std::puts("8"); }
  { auto f = [=]() { return [=]() { return b.v; }() + a.v; }; auto g = f; std::puts("9"); }
  { auto f = [=]() { for (int k = a.v; k < b.v; k++) if (c.v == k) return k; return 0; }; auto g = f; std::puts("10"); }
  { auto f = [=](int q) { return q ? b.v : a.v; }; auto g = f; std::puts("11"); }
  { auto f = [=](int q = 0) mutable { (b, a) = c; }; auto g = f; std::puts("12"); } }
