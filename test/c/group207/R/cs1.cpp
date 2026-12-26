int c[4]; struct S { int v; S(int a) : v(a) { c[0]++; } S(const S &o) : v(o.v) { c[1]++; } S(S &&o) : v(o.v) { c[2]++; } ~S() { c[3]++; } }; const S cmk(int x) { return S(x); }
struct P { int v; int w() { return 1; } int w() const { return 2; } }; const P pmk(int x) { return P{x}; }
template <class T> int k(T &&) { return 1; } template <class T> int k(const T &&) { return 2; }
int t(S s) { return s.v; } int u(const S &s) { return s.v; } S r() { return static_cast<S>(cmk(4)); } S q() { return S(cmk(3)); }
int main() { __builtin_printf("%d %d %d %d %d\n", k(static_cast<S>(cmk(1))), k(S(cmk(1))), k((S)cmk(1)), k(cmk(1)), k(static_cast<P>(pmk(1))) + 10 * k((const S)cmk(1))); c[0] = c[3] = 0; { S a = static_cast<S>(cmk(5)); S b((S)cmk(6)); auto d = S(cmk(7)); S *p = new S(S(cmk(8))); delete p; S e{static_cast<S>(cmk(9))}; __builtin_printf("%d %d %d %d\n", t(static_cast<S>(cmk(1))), u((S)cmk(2)), r().v, q().v); S &&z = static_cast<S>(cmk(1)); z.v++;
 const S &y = (0, static_cast<S>(cmk(1))); c[0] < 100 ? S(cmk(1)) : S(2); __builtin_printf("%d %d %d %d\n", c[0], c[1], c[2], c[3]); } __builtin_printf("%d %d %d %d\n", c[0], c[1], c[2], c[3]); return 0; }
