extern "C" int printf(const char *, ...);
#include <string>
#include <vector>
#include <memory>
#include <optional>
struct S { int v; S(int x) : v(x) {} S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); o.v = -1; } ~S() { printf("~%d ", v); } explicit operator bool() const { return v > 1; } };
S mk(int x) { return S(x); } void line(const char *w) { printf("%s\n", w); } S thr(int x) { if (x > 5) throw x; return S(x); }
struct G { S q{9}; S a() { return mk(6) ? q : thr(7); } S b(int k) const { return mk(6).v == k ? thr(7) : q; } S c() { auto l = [this](int k) { return mk(k) ? q : S(2); }; return l(1); } S d() { return mk(6) ? mk(5) ? q : S(3) : S(4); } };
template <class T> T tt(T x) { return mk(x.v) ? x : T(3); } template <class T> std::string st(const T &t) { return std::string(t).size() > 2 ? "long" : std::string(t); }
std::string s1(const std::vector<std::string> &v, int i) { return std::string("k").size() > v.size() ? v[i] : v.at(i) + "z"; } std::optional<S> so(int k) { return mk(k) ? std::optional<S>(mk(3)) : std::nullopt; } std::unique_ptr<S> su(int k) { return mk(k) ? std::make_unique<S>(k) : nullptr; }
S tr(int k) { try { return mk(k) ? thr(k) : S(1); } catch (int e) { printf("x%d ", e); return mk(e) ? S(e) : S(0); } } S sw(int k) { switch (k) { case 1: return mk(2) ? S(1) : S(2); default: return mk(1) ? S(3) : S(4); } } S lp(int k) { for (S i(1); ; i.v++) { S n(50 + i.v); if (i.v > k) return mk(i.v) ? i : n; } }
int main() { G g; { S x = g.a(); line("1"); } try { S x = g.b(6); } catch (int) { line("2"); } { S x = g.b(5); line("3"); } { S x = g.c(); line("4"); } { S x = g.d(); line("5"); } { S x = tt(S(4)); line("6"); }
  printf("%s %s %s\n", st("abc").c_str(), st("a").c_str(), s1({"a", "b"}, 1).c_str()); { auto o = so(1), p = so(2); printf("%d%d ", !!o, !!p); line("7"); } { auto o = su(1), p = su(2); printf("%d%d ", !!o, !!p); line("8"); } { S x = tr(1), y = tr(3), z = tr(7); line("9"); } { S x = sw(1), y = sw(2); line("A"); } { S x = lp(2); line("B"); } }
