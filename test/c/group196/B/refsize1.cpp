#include <string.h>
struct S { char b[4]; char *p; };
S gs; S &gr = gs; static char ga[4];
int j(S &o, char (&ar)[4], const S &c) { memset(o.b, 0, 12); memset(ar, 0, 13); return 0; }
int k() { S s; S &r = s; memset(r.b, 0, 14); memset(gr.b, 0, 15); char a[4]; char (&ra)[4] = a; memset(ra, 0, 16); S &&v = S(); memset(v.b, 0, 18);
  auto &w = s; memset(w.b, 0, 19); memset(&r, 0, 90); for (S *q = &s; q; q = 0) memset(q->b, 0, 20); return 0; }
template <class T> int m(T &t) { memset(t.b, 0, 21); return 0; }
int main() { S s; return m(s); }
struct Z { char b[4]; int j(Z &o) { memset(o.b, 0, 12); return 0; } };
int zf(Z &o, Z *p) { memset(o.b, 0, 13); memset(p->b, 0, 14); return 0; }

