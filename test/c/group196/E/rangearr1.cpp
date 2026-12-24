extern "C" int printf(const char *, ...);
#include <string>
#include <vector>
struct T { int n; T(int k) : n(k) {} T(const T &o) : n(o.n) { printf("copy "); } ~T() { printf("~%d ", n); } int get() const { return n; } void inc() { n++; } };
int over(int) { return 1; } int over(double) { return 2; } int over(const char *) { return 3; } int over(char) { return 4; }
template <class U> int size(const U &) { return sizeof(U); }
struct P { int a, b; int sum() const { return a + b; } };
struct Holder { P ps[2] = {{1, 2}, {3, 4}}; int total() { int s = 0; for (auto &p : ps) s += p.sum(); for (auto p : this->ps) s += p.sum(); return s; } };
int main() {
  T ts[] = {1, 2}; for (auto t : ts) printf("[%d] ", t.get()); printf("\n");
  for (T t : ts) { t.inc(); printf("[%d] ", t.get()); } printf("\n");
  for (auto &t : ts) t.inc(); for (const auto &t : ts) printf("%d ", t.get()); printf("\n");
  std::string ss[2] = {"a", "bcd"}; for (auto s : ss) { s += "!"; printf("%s %zu ", s.c_str(), s.size()); } for (auto &&s : ss) s += "?"; for (std::string s : ss) printf("%s ", s.c_str()); printf("\n");
  double ds[2] = {1, 2}; char cs[2] = {'a', 'b'}; const char *ps[] = {"x", "y"}; int is[2] = {1, 2};
  for (auto x : ds) printf("%d", over(x)); for (auto x : cs) printf("%d", over(x)); for (auto x : ps) printf("%d", over(x)); for (auto &x : is) printf("%d", over(x)); for (const auto x : cs) printf("%d", size(x)); printf("\n");
  std::vector<int> vs[2] = {{1}, {2, 3}}; int n = 0; for (auto &v : vs) for (auto x : v) n += x; for (auto v : vs) n += v.size(); printf("%d\n", n);
  P g[2][2] = {{{1, 2}, {3, 4}}, {{5, 6}, {7, 8}}}; n = 0; for (auto &r : g) for (auto &p : r) n += p.sum(); for (auto &r : g) for (auto p : r) n += p.sum(); printf("%d %d\n", n, Holder().total());
  P *pp[2] = {&g[0][0], &g[1][1]}; for (auto p : pp) printf("%d ", p->sum()); for (auto *p : pp) printf("%d ", p->sum()); for (auto &p : pp) printf("%d ", p->sum()); for (P *const p : pp) printf("%d ", p->sum()); printf("\n");
  for (auto p : pp) { if (p->a == 1) continue; printf("%d ", p->b); auto q = *p; printf("%d ", q.sum()); break; } printf("\n");
}
