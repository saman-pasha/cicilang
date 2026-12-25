// ... a member that calls itself in its definition out of the class, and one that another definition calls (1.6.214)
struct R { int k; auto h(int n); auto t(int n) const; static auto u(int n); template <class T> auto w(T n); };
auto R::u(int n) { if (n < 1) return 'a'; return u(n - 1); }
auto R::h(int n) { if (n < 1) return 1L; k++; return h(n - 1) + 2; } auto R::t(int n) const { if (n < 1) return 0.5; return t(n - 1) + u(n) - 'a'; }
template <class T> auto R::w(T n) { if (n < 1) return h(1) + 0.25; return w(n - 1) + 1; }
extern "C" int printf(const char *, ...); int main() { R r{0}; long a = r.h(3); printf("%ld %d %g %d %g\n", a, r.k, r.t(2), (int)sizeof(r.u(1)), r.w(2)); }
