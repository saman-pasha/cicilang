#include <cstdio>
struct S { static int q[]; static const char *n[]; int m() { return sizeof(int); } int late(); }; int S::q[] = {1, 2, 3}; const char *S::n[] = {"a", "b"};
int S::late() { int t = 0; for (int x : q) t += x; return t + sizeof q; }
int main() { S s; printf("%zu %zu %zu %d\n", sizeof S::q, sizeof s.q, sizeof S::n / sizeof *S::n, s.late()); return 0; }
