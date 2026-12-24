extern "C" int printf(const char *, ...);
struct I { int i; }; struct O { I i; int b; }; struct E : I { E(int k) { i = k; } ~E() {} }; struct Y { int v; operator O() const { return O{{v}, 1}; } }; struct N { O o; int z; };
int main() { Y y{7}; I a = E(3); E e(4); I b = e; O c = y; O d[1] = {y}; N n = {y, 5}; O f = {E(8), 2}; I g[2] = {e, E(6)}; O h = {e, 3}; const O &r = y;
  printf("%d %d %d %d %d %d %d %d %d\n", a.i, b.i, c.i.i, d[0].i.i, n.o.i.i, f.i.i, g[1].i, h.i.i, r.i.i); }
