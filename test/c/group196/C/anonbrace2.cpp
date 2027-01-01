// 1.6.214: ... nested, beside a base and a member that constructs, in a return, an argument, a temporary and a new-expression
extern "C" int printf(const char *, ...);
struct Ct { int v; Ct(int x) : v(x) {} };
struct B0 { int b; }; struct Q : B0 { int t; struct { int c = 7; struct { int x; int y = 8; }; int d; }; Ct e; int sum() const { return b + t * 10 + c * 100 + x * 1000 + y * 10000 + d * 100000 + e.v * 1000000; } };
struct Pt { struct { int x, y; }; const char *name; int area() const { return x * y; } };
struct R { union { struct { float r, g, b; }; float v[3]; }; int k; float sum() const { return r + g + b; } };
Pt gp{{3, 4}, "g"}; Pt ga[] = {{{1, 2}, "a"}, {{5}, "b"}}; R gr{{{1, 2, 3}}, 4};
Pt mk(int a) { return {{a, 2}, "m"}; } int use(Pt p) { return p.area() + p.name[0]; }
int main() { Q q{{1}, 2, {3, {4, 5}, 6}, 9}; Q r{{1}, 2, {3, {4}}, 9}; Q s{{1}, 2, {}, 9}; printf("%d %d %d\n", q.sum(), r.sum(), s.sum());
  Pt p{{3, 4}, "l"}; Pt a[] = {{{1, 2}, "a"}, {{5}, "b"}}; printf("%d %s %d %s %d %s\n", gp.area(), gp.name, ga[0].area(), ga[1].name, ga[1].x + ga[1].y, p.name);
  printf("%d %s %d %d %d\n", a[1].x, a[1].name, mk(5).area(), use({{2, 3}, "u"}), use(Pt{{2, 4}, "v"})); R l{{{1, 2, 3}}, 4}; printf("%g %d %g %d\n", gr.sum(), gr.k, l.sum(), l.k); Pt *n = new Pt{{6, 7}, "n"}; printf("%d %s\n", n->area(), n->name); delete n; }
