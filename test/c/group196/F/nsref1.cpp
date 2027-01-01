extern "C" int printf(const char *, ...);
struct R { int &r; int k; }; int gi = 5, gj = 6; R o{gi, 3}; R oa[2] = {{gi, 1}, {gj, 2}}; int &y = o.r; int &z = oa[1].r; int &w = (&o)->r; struct H { R h; }; H hh{{gj, 8}}; int &v = hh.h.r; const int &c = o.k; struct S { static int &s; }; int &S::s = o.r; int f() { static int &q = o.r; return ++q; }
int main() { y = 50; printf("%d %d %d\n", gi, o.r, w); z = 60; printf("%d %d %d\n", gj, v, oa[1].r); v++; o.k = 9; S::s += 2; printf("%d %d %d %d\n", gj, c, gi, f()); return 0; }
