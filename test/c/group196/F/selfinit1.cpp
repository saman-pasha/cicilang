extern "C" int printf(const char *, ...);
template <class T> T id(T t) { return t; } template <class T> int sz(T &) { return sizeof(T); } int ov(char &) { return 1; } int ov(long &) { return 2; } struct S { int k; S(int a) : k(a) {} S(S *p) : k(p != 0) {} int m() { return 7; } }; template <class T> int isp(T *p) { return p ? sizeof(T) : 0; }
long x = 5; int g = sz(g); char gc = ov(gc) + sz(gc);
int main() { char x = sz(x); long y = sz(y); { long x = ov(x) * 10 + sz(x); printf("%ld\n", x); } { char y = ov(y); printf("%d\n", y); } S s = S(&s); S t(isp(&t)); int a[3] = {sz(a), (int)sizeof(id(a)), 1}; int i = [&] { return sz(i); }(); static int st = sz(st); const int ci = sz(ci);
 for (long q = ov(q); q < 3; q++) printf("q%ld ", q); if (int w = sz(w)) printf("w%d ", w); int (&r)[3] = a; auto l = sizeof(x); long z1 = 1, z2 = sz(z2) + z1; char c1 = 1, c2 = ov(c2) + ov(z1);
 printf("%d %ld %d %d %d %d %d %d %d %d %d %d %zu %ld %d\n", x, y, s.k, t.k, a[0], a[1], i, st, ci, g, gc, r[2], l, z2, c2); }
