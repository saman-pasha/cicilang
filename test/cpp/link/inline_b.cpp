// cicilang 1.6.156: inline_a.cpp's twin; built by cicilang++ and by clang++
#include <string>
inline int twice(int x) { return 2 * x; }
constexpr int thrice(int x) { return 3 * x; }
struct P { int k; P(int v) : k(v) {} int get() const { return k; } int add(int d) const { return k + d; } friend int peek(const P &p) { return p.k * 2; } };
struct VB { int v; VB() : v(1) {} };
struct VD : virtual VB { int w; VD() : w(2) {} int sum() const { return v + w; } };
struct VE : VD { int e; VE() : e(3) {} int all() const { return sum() + e; } };
inline int counter() { static int c = 0; return ++c; }
int from_b(int x) { P q(x); VD d; VE e; counter(); return twice(q.get()) + thrice(1) + q.add(0) - x + peek(q) - 2 * x + d.sum() - 3 + e.all() - 6; }
int length_of(std::string &s) { return (int)s.size(); }
int quiet(int x) noexcept { return x + 1; }
int maybe(int x) noexcept(sizeof(int) > 8) { if (x) throw x + 1; return 0; }
int twin(int x) noexcept { return x * 10; }
int twin(double d) { throw (int)d; }
