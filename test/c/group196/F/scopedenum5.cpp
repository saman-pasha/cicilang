// objects that `auto' and templates give a scoped enumeration, compared and switched over (1.6.214)
extern "C" int printf(const char *, ...);
enum class E : unsigned char { a, b, c }; enum class F; enum class F { x = 1, y = 2 }; namespace n { struct H { enum class I { r, s }; I i = I::s; bool is(I k) const { return i == k; } }; }
template <class T> bool eq(T u, T v) { return u == v; } template <E V> struct K { static constexpr bool is_b = V == E::b; }; struct Bf { E e : 4; F f; }; E next(E e) { return e == E::c ? E::a : static_cast<E>(static_cast<int>(e) + 1); }
constexpr F operator|(F l, F r) { return static_cast<F>(static_cast<int>(l) | static_cast<int>(r)); } constexpr bool any(F f) { return f != F{}; }
template <class T> int sw(T t) { switch (t) { case T::a: return 1; case T::b: return 2; default: return 0; } } struct P { E first; int second; };
int main() { auto c = static_cast<E>(2); P p{E::c, 4}; auto [k, z] = p; const auto &rk = p.first; Bf bf{E::b, F::x}; const E ce = E::b; E arr[] = {E::a, E::c};
  switch (c) { case E::c: printf("c\n"); break; case E::a: case E::b: break; } printf("%d %d %d %d %d\n", c == E::c, c < E::a, eq(c, E::c), K<E::b>::is_b, k == E::c);
  printf("%d %d %d %d\n", rk == E::c, bf.e == E::b, bf.f == F::x, ce == next(E::a)); for (auto e : arr) printf("%d", e == E::a); auto l = [](auto x) { return x == E::b; }; auto m = [&](E x) { return x == ce && x < k; };
  printf(" %d %d %d %d\n", l(E::b), m(E::b), any(F::x | F::y), sw(E::b)); n::H h; printf("%d %d %d\n", h.is(n::H::I::s), h.i == n::H::I::r, c == E{2}); auto &&w = next(c); auto q = c == E::c ? c : ce; printf("%d %d\n", w == E::a, q == c); }
