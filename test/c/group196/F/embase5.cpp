extern "C" int printf(const char *, ...);
struct E { E(int k = 1) { printf("E%d ", k); } ~E() { printf("~E "); } };
struct M { int m = 1; };
struct A1 : E { int z; };
struct A2 : M, E { int z; };
void g(A1 a) { printf("%d ", a.z); }
void f(A2 a) { printf("%d %d ", a.m, a.z); }
struct H { A2 a; int h; };
struct H1 { A1 a; int h; };
int main() {
  g({{2}, 4}); printf("\n");
  { A1 v[2] = {{{1}, 1}, {{2}, 2}}; printf("%d ", v[1].z); } printf("\n");
  { H1 h{{{2}, 3}, 4}; printf("%d %d ", h.a.z, h.h); } printf("\n");
  { H h{{{1}, {2}, 3}, 4}; printf("%d %d ", h.a.z, h.h); } printf("\n");
}
