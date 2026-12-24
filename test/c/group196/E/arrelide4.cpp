extern "C" int printf(const char *, ...);
struct I { int i; }; struct O { I i; int b; }; struct Q { int id; ~Q() {} }; struct W { Q q; int z; }; Q mk(int i) { return Q{i}; } struct E : I { E(int k) { i = k; } ~E() {} }; struct Y { int v; operator O() const { return O{{v}, 1}; } operator W() const { return W{Q{v}, 1}; } };
int main() {
  O o[] = {I{1}, 2, I{3}, 4}; printf("%d %d\n", (int)(sizeof o / sizeof *o), o[1].b); I i{8}; O p[] = {i, 2, 5, 4}; printf("%d %d\n", (int)(sizeof p / sizeof *p), p[1].b);
  W w[] = {1, 2, 3, 4, Q{6}, 7}; printf("%d %d %d\n", (int)(sizeof w / sizeof *w), w[1].q.id, w[2].q.id); W v[] = {mk(3), 2, mk(4), 4}; printf("%d %d %d\n", (int)(sizeof v / sizeof *v), v[1].q.id, v[1].z);
  Q q{4}; W x[] = {q, 2, q, 4, 6}; printf("%d %d %d\n", (int)(sizeof x / sizeof *x), x[1].q.id, x[2].q.id); Y y{7}; W z[] = {y, y}; printf("%d %d\n", (int)(sizeof z / sizeof *z), z[1].q.id); O r[] = {y, y}; printf("%d %d\n", (int)(sizeof r / sizeof *r), r[1].i.i);
  O s[] = {E(3), 2, E(4), 5}; printf("%d %d\n", (int)(sizeof s / sizeof *s), s[1].i.i); W k[] = {w[0], w[1]}; printf("%d %d\n", (int)(sizeof k / sizeof *k), k[1].z);
}
