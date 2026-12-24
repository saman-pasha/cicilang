// an aggregate's temporaries, its members' items and what a call's value of its class initializes
extern "C" int printf(const char *, ...);
struct Q { int id; ~Q() { printf("~%d ", id); id = -1; } int get() const { return id; } const Q &self() const { return *this; } }; struct S { Q q; int n; }; Q mk(int k) { return Q{k}; }
struct D : Q { int z; }; struct A1 { int a; }; struct B1 { int b; }; struct D2 : A1, B1 { int z; }; struct E1 : A1 { Q q; };
struct H { Q a; Q b; H(int k) : a(Q{k}), b{k + 1} {} }; struct H2 { S a; Q q[2]; H2(int k) : a{{k}, 2}, q{1, k} {} H2(const S &s) : a(s), q{} {} H2() : a{Q{9}, 8}, q{Q{1}, mk(2)} {} };
struct M { Q q = Q{9}; Q r{8}; S s = {{4}, 5}; S t = S{Q{8}, 9}; Q d[2] = {1, 2}; Q m = mk(6); int k = Q{7}.id; }; struct M2 { Q q = Q{9}; int z; };
struct S5 { Q q[2]; S t; int n; }; int thr(int k) { try { if (k) throw Q{k}; } catch (const Q &q) { return q.id; } return 0; } int f0(Q q) { return q.id; } int r0(const Q &q) { return q.id; }
int main() {
  int c = 1; { D dd{{21}, 3}; printf("%d %d %d %d|\n", D{{22}, 4}.z, dd.id, D2{{22}, {3}, 4}.b, E1{{5}, {6}}.q.id); } printf("%d %d|\n", thr(3), thr(0));
  { Q a{1}, b{2}; a = Q{35}; printf("|\n"); b = mk(36); printf("%d|\n", a.id > 0 ? Q{37}.id : mk(38).id); printf("%d|\n", a.id > 90 ? Q{37}.id : mk(38).id); Q t = c ? Q{39} : mk(1); }
  { S s2{Q{7}, 8}; Q *q = new Q(Q{14}); delete q; S5 a{{Q{1}, Q{2}}, {Q{3}, 4}, 5}; S b{.q = Q{6}, .n = 7}; S5 d{Q{1}, 2, 3, 4, 5}; S x = {mk(3), 2}; S e = {c ? Q{4} : mk(5), 6}; printf("%d %d|\n", a.n + b.n + d.n, x.q.id + e.q.id); }
  { H h(10); H2 i(11), j(i.a), k; M m; M2 n{Q{3}, 4}, o{}; printf("%d %d %d %d %d %d %d|\n", h.b.id, i.a.n, j.q[1].id, k.a.n, m.k + m.t.n, n.q.id, o.q.id); } printf("\n");
  printf("%d ", (c ? Q{5} : Q{6}).id); printf("%d ", f0(c ? Q{5} : Q{6})); printf("%d ", f0(Q(Q{5}))); printf("%d ", Q{5}.self().id); printf("%d ", ((void)Q{5}, 2)); printf("%d ", Q().id); printf("%d ", f0({})); printf("%d ", r0({7})); printf("%d ", Q{5}.get()); Q{8}; printf("|\n");
}
