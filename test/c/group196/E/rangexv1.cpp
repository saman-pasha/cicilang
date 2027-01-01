extern "C" int printf(const char *, ...);
struct T { int v; ~T() { printf("~%d ", v); } }; struct Rg { T d[2]; int e[3]; }; Rg mk(int k) { return Rg{{{k}, {k + 1}}, {k, 2, 3}}; }
struct C { int e[3] = {4, 5, 6}; int k; C(int k) : k(k) {} ~C() { printf("~C%d ", k); } };
int main() { int n = 0;
  { auto &&r = mk(1).d; printf("a%d ", r[1].v); auto &&q = mk(5).e; printf("b%d ", q[0]); auto &&c = C(1).e; printf("c%d ", c[1]); } printf("|\n");
  for (int x : mk(10).e) printf("%d ", x); printf("|\n");
  for (auto &x : mk(20).d) printf("%d ", x.v); printf("|\n");
  for (int x : C(2).e) printf("%d ", x); printf("|\n");
  for (const T &x : mk(30).d) printf("%d ", x.v); printf("|\n");
  for (auto &&x : C(3).e) printf("%d ", ++x); printf("|\n");
  return 0; }
