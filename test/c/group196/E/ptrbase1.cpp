extern "C" int printf(const char *, ...);
struct B1 { int i; }; struct B2 { int j; }; struct Dv : B1, B2 { int k; }; struct V { virtual int f() { return 1; } int z = 9; }; struct W : B1, V { int f() { return 2; } }; Dv dd; W ww;
B2 *s1 = &dd; B2 *bs[] = {&dd}; const B2 *cs[2] = {nullptr, &dd}; V *vs[] = {&ww}; struct R { B2 *p; int n; } r = {&dd, 1}; R rs[] = {{&dd, 1}, {s1, 2}}; V &vr = ww; Dv da[2]; B2 *as[] = {&da[1], da}; B2 *a1 = da; B2 *a2 = &da[1];
int main() { dd.i = 5; dd.j = 6; da[0].i = 1; da[0].j = 2; da[1].j = 4; static B2 *ls = &dd; static B2 *lb[] = {&dd}; static R lr = {&dd, 3}; B2 *lo[] = {&dd}; R l2 = {&dd, 4};
  printf("%d %d %d %d %d\n", s1->j, bs[0]->j, cs[1]->j, vs[0]->f(), vs[0]->z); printf("%d %d %d %d\n", r.p->j, rs[0].p->j, rs[1].p->j, vr.z); printf("%d %d %d %d\n", as[0]->j, as[1]->j, a1->j, a2->j); printf("%d %d %d %d %d\n", ls->j, lb[0]->j, lr.p->j, lo[0]->j, l2.p->j); }
