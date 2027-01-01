struct T { int k; volatile int m; }; volatile int vi; volatile T vt; T t;
void g(const int &); void g2(const T &); struct D : T {}; volatile D vd;
const T &q1 = vd; const long &l = vi; const int &a = t.m; const int &b = vt.k; const volatile int &c = vi; const int &d = (int)vi; const int &e = vi + 1;
struct W { const int &r; W(volatile int &x) : r(x) {} };
void f(volatile int *p, const volatile T &z) { g(vi); g2(vt); const int &a = *p; const int &b = p[1]; const int &c = z.k; const int cc = vi; const int &dd = cc; const int &l2(vi); for (const int &i = vi; ; ) ; }
const int &h() { return vi; }
