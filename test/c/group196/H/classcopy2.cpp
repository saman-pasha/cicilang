// each clone and each drop of such a copy, printed as clang++ prints those of a class that copies its string (1.6.214)
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include "clonetrack.pl"
struct Named { tag<int> t; int n; Named(const char *s, int k) : t(tagged<int>(s, k)), n(k) {} };
struct Der : Named { tag<int> u; Der(const char *a, const char *b) : Named(a, 1), u(tagged<int>(b, 2)) {} };
static void take(Named x) { std::printf("take %d\n", x.n); }
static Named give(const Named &x) { Named r = x; r.n++; return r; }
int main() {
  Named a("a", 1); { Named b = a; std::printf("b %d %d\n", b.n, b.t.val); }
  take(a); { Named c = give(a); std::printf("c %d\n", c.n); }
  Named e("e", 5); e = a; std::printf("e %s %d\n", e.t.tag, e.n); e = e; std::printf("e %s\n", e.t.tag);
  Der d("x", "y"); Der f = d; std::printf("f %s %s\n", f.t.tag, f.u.tag); Named g = f; std::puts(g.t.tag);
  return 0;
}
