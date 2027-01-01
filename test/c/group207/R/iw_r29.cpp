#include <utility>
extern "C" int printf(const char *, ...);
// `this' is a prvalue, of the class's own type in a constructor and a destructor too
template <class T> int vc(T &&) { return __is_lvalue_reference(T) ? 1 : 0; } int ov(struct C1 *&&); int ov(struct C1 *const &);
struct C1 { int k = 2, s = 0; C1() { s = vc(this) + vc(*this) * 10 + ov(this) * 100; } int a() { return vc(this) + vc(*this) * 10; } int b() { return ov(this); } int c() { auto &&r = this; static_assert(__is_same(decltype(r), C1 *&&)); auto l = [&] { return vc(this) * 100 + vc(*this) * 10 + ov(this); }; return l(); } int d() const { const C1 *const &p = this; return p->k; } };
int ov(C1 *&&) { return 3; } int ov(C1 *const &) { return 4; }
struct H { C1 *p; H(C1 *&&x) : p(x) { } }; struct C2 { H h; int z = 5; C2() : h(nullptr) { } H mk(C1 *q) { return H(std::move(q)); } template <class... A> int em(A &&...a) { return (vc(std::forward<A>(a)) + ...); } int g() { return em(this, *this, z); } };
int main() { C1 x; C2 y; printf("%d %d %d %d %d %d\n", x.s, x.a(), x.b(), x.c(), x.d(), y.g()); }
