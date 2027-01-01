#include <cstdlib>
template <class T> void drop(T *p) noexcept { free(p); }
int main() { own int *v = (int *)calloc(2, sizeof(int)); if (!v) return 1; v[0] = 1; drop(v); free(v); return 0; }
