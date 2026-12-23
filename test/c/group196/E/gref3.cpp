// references to const over a constant object of another type
#include <cstdio>
const int kc = 4; const int &c1 = 5; const int &c2 = kc; const double &c3 = 3; const double &c4 = kc; const int &c5 = kc + 1; int main() { printf("%d %d %g %g %d\n", c1, c2, c3, c4, c5); }
