#include <stdio.h>
struct Z { int z = 3; virtual int zz() { return z; } }; struct B { int b = 4; virtual int bb() { return b; } }; struct D : Z, B { int d = 5; }; struct DV : virtual B { int e = 6; };
D gd; DV gv;
struct V1 { virtual B *f() { return nullptr; } virtual B &r() { static B x; return x; } virtual int last() { return 1; } virtual ~V1() {} };
struct V2 : V1 { D *f() override { return &gd; } D &r() override { return gd; } int last() override { return 2; } virtual int more() { return 22; } };
struct V3 : V2 { D *f() override { return nullptr; } int more() override { return 33; } };
struct V4 : V1 { DV *f() override { return &gv; } DV &r() override { return gv; } };
int main() { V2 b; V3 c; V4 e; V1 *p = &b; printf("%d %d %d\n", p->f()->b, p->r().bb(), p->last()); V2 *q = &b; printf("%d %d %d\n", q->f()->d, q->r().d, q->more()); V2 *s = &c; printf("%d %d %d %d\n", s->f() == nullptr, ((V1 *) s)->f() == nullptr, s->r().d, s->more()); V4 *w = &e; V1 *v = &e; printf("%d %d %d %d\n", w->f()->e, w->r().e, v->f()->b, v->r().b); }
