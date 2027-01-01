#include <cstdio>
struct S { int v; S(int x) : v(x) { printf("+%d ", v); } S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); } ~S() { printf("-%d ", v); } };
struct N { S a; S b = S(7); int k = 5; };
struct A { S s; S t = S{3}; S u = {4}; S w{S{5}}; N n; A() : s(S{1}), n(N{S(8)}) {} A(int k) : s{S{k}}, w(k > 3 ? S{k} : S(2)), n{S(k + 1), S(k + 2)} {} A(char) : s(static_cast<S>(6)), n({S{9}, 1}) {} };
int main() { { A a; printf("| "); } printf("\n"); { A a(6); printf("| "); } printf("\n"); { A a('c'); printf("| "); } printf("\n"); { N *p = new N(N{S{1}, S{2}, 3}); printf("| "); delete p; } printf("\n"); { S *p = new S{S{4}}; printf("| "); delete p; } printf("\n"); }
