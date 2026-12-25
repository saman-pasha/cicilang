#include <cstdlib>
template <class T> T pick(T *p, int i) noexcept { return p[i]; }
int main() { own int *v = (int *)calloc(2, sizeof(int)); if (!v) return 1; return pick(v, 1); }
