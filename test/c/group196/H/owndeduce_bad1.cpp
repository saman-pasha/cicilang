#include <cstdio>
#include <cstdlib>
template <class T> T *step(T *p, int i) noexcept tie p { return p + i; }
int main() { own int *v = (int *)calloc(2, sizeof(int)); if (!v) return 1; int *q = step(v, 1); free(v); printf("%d\n", *q); return 0; }
