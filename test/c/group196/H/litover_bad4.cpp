// an empty aggregate over a live field, in C++
#include <cstdlib>
#include <cstring>
struct mat { own double *a; own char *name; int n; };
int main() { mat m = {}; m.name = strdup("b"); m = mat{}; free(m.a); free(m.name); return 0; }
