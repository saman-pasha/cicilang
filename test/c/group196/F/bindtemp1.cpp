// structured bindings over a temporary of a class with a destructor, and over an xvalue: the names of the one object
extern "C" int printf(const char *, ...);
namespace std { template <class T> struct rr { using type = T; }; template <class T> struct rr<T &> { using type = T; }; template <class T> typename rr<T>::type &&move(T &&t) { return static_cast<typename rr<T>::type &&>(t); } }
struct S { int k; S(int x) : k(x) { printf("s%d ", k); } ~S() { printf("~s%d ", k); } int get() const { return k; } };
struct Q { bool h; int v; Q(int x) : h(true), v(x) { printf("make "); } Q(const S &s) : h(false), v(s.k) { printf("from "); } Q(const Q &o) : h(o.h), v(o.v) { printf("copy "); } ~Q() { printf("end %d\n", v); } };
struct A { S s; int n; };
struct P { int a; int b : 5; Q q; int &r; };
struct W { Q q; };
Q mq() { return 1; }
A ma() { return {3, 4}; }
Q &rq() { static Q q{8}; return q; }
int gi = 5;
P gp{1, 2, 3, gi};
P &&xp() { return static_cast<P &&>(gp); }
int one(int t) { auto [i, j] = Q{1}; return t + i + j; }
int two(int t) { auto [i, j] = Q(S(4).get()); return t + i + j; }
int three(int t) { const auto &[i, j] = Q{S{5}}; t += i + j; auto &&[k, l] = Q(6); l++; return t + l; }
int four(int t) { auto [i, j] = t ? Q{1} : Q{2}; return i + j; }
int five() { auto [s, n] = A{2, 3}; auto [r, m] = ma(); return s.k + n + r.k + m; }
int six() { int t = 0; for (int k = 0; k < 2; k++) { auto [i, j] = Q{k}; t += j; if (k) break; } return t; }
int main() {
  printf("= %d\n", one(1)); printf("= %d\n", two(1)); printf("= %d\n", three(1)); printf("= %d\n", four(0)); printf("= %d\n", five()); printf("= %d\n", six());
  if (auto [i, j] = Q{1}; j) printf("in %d\n", i + j);
  { auto &[i, j] = rq(); j++; auto [c, d] = rq(); d++; printf("%d %d\n", j, d); }
  { auto &&[i, j] = static_cast<Q &&>(rq()); j = 7; printf("%d\n", rq().v); }
  { Q q{3}; auto &&[i, j] = std::move(q); j = 7; const auto &[k, l] = std::move(q); q.v++; auto [m, n] = std::move(q); n = 0; printf("%d %d\n", q.v, l); }
  { auto &&[a, b, c, d] = xp(); a = 5; b = 6; c.v = 7; d = 8; printf("%d %d %d %d\n", gp.a, gp.b, gp.q.v, gi); }
  { auto &&[a, b, c, d] = P{4, 5, 6, gi}; d++; printf("%d\n", a + b + c.v + gi); }
  { int m[2] = {1, 2}; auto &&[x, y] = std::move(m); x = 9; printf("%d\n", m[0]); }
  { W w{2}; auto &&[i, j] = std::move(w).q; j = 4; printf("%d\n", w.q.v); }
  auto g = [&] { auto [i, j] = Q{6}; return j; };
  printf("%d\n", g());
  return 0;
}
