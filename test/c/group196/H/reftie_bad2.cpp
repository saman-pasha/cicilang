#include <cstdio>
#include <cstdlib>
struct sc { own int *v; int n; int &operator[](int i) noexcept tie this { return v[i]; } void grow() noexcept { own int *t = (int *)realloc(v, 40); if (t) v = move(t); } };
int main() { sc s = {(int *)calloc(1, sizeof(int)), 1}; if (!s.v) return 1; int &r = s[0]; r = 3; s.grow(); printf("%d\n", r); free(s.v); return 0; }
