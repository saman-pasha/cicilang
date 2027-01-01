struct P;
namespace n { class N; }
int f(P *p) { return p->x; }
int g(P &r) { return r.y; }
int g2(P &r) { return sizeof(r); }
int h(n::N *q) { return q->z; }
int i(P *p) { return p[1].x; }
P *j(P *p) { return p + 1; }
int last() { return undecl; }
