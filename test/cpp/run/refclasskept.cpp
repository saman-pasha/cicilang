#include <stdio.h>
struct S { int v; };
struct D : S { int w; };
struct T { S s; operator S &() { return s; } };
struct U { S s; operator S() const { return s; } };
struct V { S s; };
struct T2 { S s; using SR = S &; operator SR() { return s; } };
struct R { S s; operator S &() { return s; } };
R gr = {{30}};
R &mkr() { return gr; }
struct F { R r() { return R{{40}}; } R &lr() { return gr; } };
R mkv() { return R{{50}}; }
T2 mkt2() { T2 x{{60}}; return x; }
int main() {
    T t{{3}}; D d; d.v = 4; d.w = 5; U u{{6}}; V v{{7}};
    S &a = t; a.v++;
    S &b = d; b.v++;
    const S &c = u;
    S &&e = u;
    S &f = v.s; f.v++;
    S *p = &v.s; S &g = *p; g.v++;
    T2 t2{{20}}; S &h = t2; h.v++;
    S &i = R(); S &j = mkr(); j.v++; F fo; S &k = fo.r(); S &l = fo.lr(); l.v++;
    S &m = mkv(); S &n = mkt2();
    printf("%d %d %d\n", i.v, gr.s.v, k.v);
    printf("%d %d\n", m.v, n.v);
    printf("%d %d %d %d %d %d %d\n", t.s.v, d.v, c.v, e.v, v.s.v, g.v, t2.s.v);
    return 0;
}
