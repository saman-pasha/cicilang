#include <cstdio>
struct S { int v; S(int x) : v(x) { printf("+%d ", v); } S(const S &o) : v(o.v) { printf("c%d ", v); } ~S() { printf("-%d ", v); } };
struct N { S a; S b = S(7); int k = 5; };
int main() { { N q{S(1), S(2)}; printf("| "); } { N q = N{S(1), S(2), 9}; printf("| "); } { N q = {S(1)}; printf("%d | ", q.k); } printf("\n"); }
