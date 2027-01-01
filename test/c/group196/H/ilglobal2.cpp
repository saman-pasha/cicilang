// ... and a reference's object, a function's value in the list
#include <cstdio>
#include <initializer_list>
struct L { int n; L(int a) : n(100 + a) {} L(std::initializer_list<int> l) : n((int)l.size()) {} };
int five() { return 5; }
L g6{five()};
L g1 = {5}; L g2{5}; L g3 = L{5}; const L &g4 = L{5}; static L g5{5};
int main() { static L s1{5}; static L s2 = {5}; static L s3 = L{5}; std::printf("%d %d %d %d %d %d %d %d %d\n", g6.n, g1.n, g2.n, g3.n, g4.n, g5.n, s1.n, s2.n, s3.n); return 0; }
