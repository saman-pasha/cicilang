// a small vector class of records by hand, its iteration by pointers, an algorithm through a function reference
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct rec { own char *name; int score; };
class recs {
  own rec *v = nullptr; int n = 0, cap = 0;
public:
  recs() = default; recs(const recs &) = delete; recs &operator=(const recs &) = delete;
  recs(recs &&o) noexcept : v(move(o.v)), n(o.n), cap(o.cap) { o.v = nullptr; o.n = o.cap = 0; }
  ~recs() { clear(); free(v); }
  void clear() noexcept { for (rec *r = begin(); r != end(); ++r) free(r->name); n = 0; }
  rec *begin() noexcept tie this { return v; }
  rec *end() noexcept tie this { return v + n; }
  bool add(const char *name, int score) noexcept { if (n == cap) { int c = cap ? 2 * cap : 2; own rec *t = (rec *)realloc(v, c * sizeof(rec)); if (!t) return false; v = move(t); cap = c; } v[n].name = strdup(name); v[n++].score = score; return true; }
  template <class L> void sort(L less) noexcept { for (int i = 1; i < n; i++) for (int j = i; j > 0 && less(v[j], v[j - 1]); j--) { rec t = move(v[j]); v[j] = move(v[j - 1]); v[j - 1] = move(t); } }
  int size() const noexcept { return n; }
};
static recs top(recs &from, int min) noexcept { recs r; for (rec &x : from) if (x.score >= min) r.add(x.name, x.score); return r; }
int main() { recs a; a.add("ann", 3); a.add("bob", 9); a.add("cy", 5); a.sort([](const rec &x, const rec &y) { return x.score > y.score; }); for (rec &r : a) printf("%s%d ", r.name, r.score); recs t = top(a, 5); printf("%d", t.size()); for (rec &r : t) { r.score++; printf(" %s%d", r.name, r.score); } puts(""); return 0; }
