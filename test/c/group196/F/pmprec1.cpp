extern "C" int printf(const char *, ...);
struct N { int v; N *l; N *r; N *up() { return r; } }; struct Q { N n; int k; };
template <class... P> auto go(N *p, P... ps) { return (p ->* ... ->* ps); }
template <class T, class... P> decltype(auto) rd(T &&t, P... ps) { return (t .* ... .* ps); }
int main() { N c{3, 0, 0}, b{2, &c, &c}, a{1, &b, &b}; printf("%d\n", go(&a, &N::l, &N::r)->v); Q q{{4, 0, 0}, 5}; printf("%d\n", rd(q, &Q::n, &N::v)); rd(q, &Q::k) = 6; printf("%d\n", q.k);
  int N::*pv = &N::v; int i = 2; printf("%d %d %d %d\n", i * a.*pv + 1, a.*pv * i, a.*pv << i, i - a.*pv); N ar[2] = {a, b}; int N::*pa[2] = {pv, pv}; printf("%d %d\n", ar[1].*pa[0], (ar + 1)->*pa[1]); a.*pv = 7; a.*pv += 1; ++(a.*pv); printf("%d\n", (a.*pv)++); printf("%d %d\n", a.*pv == 10 ? a.*pv : 0, a.*pv + 1); (&a)->*pv = 3, (void) 0; printf("%d\n", a.v); N *(N::*mf)() = &N::up; printf("%d\n", (a.*mf)()->v); printf("%d\n", ((a.*mf)()->*mf)()->*pv); return 0; }
