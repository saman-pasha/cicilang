#include <cstdio>
struct D { int v; ~D() { printf("-%d ", v); } };
struct N { D a; D b = D{7}; int k; };
struct Nn { N n; Nn() : n(N{D{60}, D{61}, 3}) {} Nn(int) : n(N{D{62}}) {} };
int main() { { N q(N{D{60}, D{61}, 3}); printf("| "); } { N q = N{D{60}, D{61}, 3}; printf("| "); } { N *p = new N(N{D{60}, D{61}, 3}); printf("| "); delete p; } { Nn n; printf("| "); } { Nn n(2); printf("| "); } printf("\n"); }
