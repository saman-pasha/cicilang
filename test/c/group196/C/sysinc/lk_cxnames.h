#ifndef LK_CXNAMES_H
#define LK_CXNAMES_H
inline int lk_up(int c) { return c + 1; }
inline int lk_ov(int a) { return a * 2; }
inline int lk_ov(double a, const char *s) { return (int)a + s[0]; }
struct LkC { int v; LkC(int x) : v(x) {} int im(int a) const { return v + a; } static int st(int a) { return a * 3; } LkC &operator+=(int a) { v += a; return *this; } };
inline int lk_va(int n, ...) { return n + 40; }
extern "C" { inline int lk_cl(int a) { return a - 1; } }
#endif
