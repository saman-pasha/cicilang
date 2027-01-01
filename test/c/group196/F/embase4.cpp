extern "C" int printf(const char *, ...);
struct E { E(int k = 1) { printf("E%d ", k); } ~E() { printf("~E "); } };
struct G { ~G() { printf("~G "); } }; struct Em { };
struct M { int m = 1; };
struct A1 : E { int z; };
struct A2 : M, E { int z; };
struct A3 : E, Em, G { int z; int w = 6; };
struct A4 : M, Em { int z; };
void f(A2 a) { printf("%d %d ", a.m, a.z); }
A1 r() { return {{4}, 9}; }
struct H { A2 a; int h; };
int main() {
  { A1 a{{}, 2}, b{{5}, 3}, c{}; printf("%d %d %d ", a.z, b.z, c.z); } printf("\n");
  { A2 a{{3}, {}, 2}, b{{4}, {5}, 3}, c{}, d = {{8}}; printf("%d %d %d %d %d ", a.z, b.z, c.z, a.m, d.m); } printf("\n");
  { A3 a{{}, {}, {}, 2}, b{}; printf("%d %d %d ", a.z, a.w, b.w); } printf("\n");
  { A4 a{{7}, {}, 2}; printf("%d %d ", a.z, a.m); } printf("\n");
  f({{3}, {2}, 4}); printf("\n"); f(A2{{5}, {}, 6}); printf("\n");
  { A1 a = r(); printf("%d ", a.z); } printf("\n");
  { H h{{{1}, {2}, 3}, 4}; printf("%d %d ", h.a.z, h.h); } printf("\n");
  { A2 *p = new A2{{3}, {7}, 2}; printf("%d ", p->z); delete p; } printf("\n");
  { A2 v[2] = {{{1}, {1}, 1}, {{2}, {2}, 2}}; printf("%d ", v[1].z); } printf("\n");
}
