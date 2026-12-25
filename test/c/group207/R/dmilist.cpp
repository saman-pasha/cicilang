// A BRACED LIST OF ONE ITEM IN A DEFAULT MEMBER INITIALIZER gives an aggregate its first member, and is no conversion ([dcl.init.list]/3.4).
extern "C" int printf(const char *, ...);
struct Tr { int v, w; int get() { return v; } }; struct Q { int id; ~Q() { id = 0; } }; struct S { Q q; int n; };
struct H { Tr t{6}; Tr u = {4}; H(int) {} H() : t{1} {} }; struct M { Q r{8}; S s = {{4}, 5}; Q d[2] = {1, 2}; Q q = Q{9}; };
int main() { H h(1); H g; M m; printf("%d %d %d %d %d %d %d\n", h.t.v, h.u.v, g.t.v, m.r.id, m.s.q.id, m.d[1].id, m.q.id); return 0; }
