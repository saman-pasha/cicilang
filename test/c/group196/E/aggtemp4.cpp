extern "C" int printf(const char *, ...);
struct Q { int id; ~Q() { printf("~%d ", id); } }; struct T { int id; T(int i) : id(i) {} T(const T &o) : id(o.id + 100) { printf("c%d ", id); } ~T() { printf("~T%d ", id); } };
struct S { Q q[2]; int n; }; struct U { T t; int n; }; struct D : Q { int z; }; struct W { U u; Q q; };
int h() { return 9; }
S g1 = S{{{1}, {2}}, 3}; S g2(S{{{4}, {h()}}, 5}); S g3{S{{{6}, {7}}, 8}}; U g4 = U{T(10), 11}; U g5{U{T(h()), 12}}; D g6 = D{{13}, 14}; S g7[2] = {S{{{15}, {16}}, 17}, {{{18}, {h()}}, 20}}; U g8[2] = {U{T(21), h()}, {T(22), 23}}; W g9{{T(24), 25}, {26}};
int f(U u) { return u.t.id; } int r(const U &u) { return u.n; }
int main() { printf("%d %d %d %d %d %d %d %d %d|\n", g1.n, g2.q[1].id, g3.n, g4.t.id, g5.n, g6.z, g7[1].q[1].id, g8[0].n, g9.u.n);
  U a = U{T(1), 2}; U b(a); U c{a}; U d = {T(3), h()}; printf("|%d %d %d %d\n", b.t.id, c.t.id, d.n, f(a)); printf("%d\n", f(U{T(4), 5})); printf("%d\n", r(U{T(6), 7})); printf("%d\n", r({T(6), 7})); U{T(8), 9}; printf("|\n");
  static U s{T(h()), 1}; static U s2 = U{T(31), h()}; static U s3[2] = {U{T(32), 1}, {T(33), h()}}; printf("%d %d %d\n", s.t.id, s2.n, s3[1].n); U *p = new U{T(34), 1}; delete p; U *q = new U[2]{{T(35), 1}, U{T(36), 2}}; delete[] q;
  try { throw U{T(37), 1}; } catch (const U &u) { printf("caught %d ", u.t.id); } printf("\n"); W w{a, {40}}; W v = w; D e[2] = {{{41}, 42}, D{{43}, 44}}; printf("%d %d\n", v.u.t.id, e[1].z); return 0; }
