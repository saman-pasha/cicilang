extern "C" int printf(const char *, ...);
struct Str { const char *s; int n; Str(const char *p) : s(p), n(0) { while (p[n]) ++n; } };
template <class T, int N> struct Arr { T d[N]; }; template <class T, class... U> Arr(T, U...) -> Arr<T, 1 + sizeof...(U)>;
template <class T> struct W { T t; int k; W(T x, int y = 0) : t(x), k(y) {} W(int, int, int) : t(), k(9) {} }; W(int, int, int) -> W<long>; W(short) -> W<char>;
template <class T> struct Z { long v; Z(long x) : v(x) {} }; Z(long) -> Z<int>;
int main() { Arr a{1, 2, 3}; W w(2.5), x(1, 2, 3), y(short(3)), z("ab", 7); Z q(5); Z r{'c'};
  printf("%d %g %d %d %d %d %d %d\n", (int)sizeof(a), w.t, (int)sizeof(x.t), x.k, (int)sizeof(y.t), z.k, (int)q.v, (int)r.v); return 0; }
