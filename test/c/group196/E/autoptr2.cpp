int g; int *gp = &g; typedef int *IP; IP ip() { return gp; }
auto *a1(int x) { return x; }
auto *a2() { return ip(); }
struct S { int v; auto *m() { return v; } auto *n() { return this; } };
auto l = [](int *p) -> auto * { return p; };
auto *a3() { return "abc"; }
auto *a4(int k) { if (k) return gp; return &g; }
auto *a5(); int main() { S s; char c = *a3(); return *a2() + s.n()->v + *l(gp) + *a4(1) + c; }
