#include <cstdlib>
#include <cstring>
struct it { int k; own char *str; };
static void maybe(it &v, int k) noexcept { if (k) { free(v.str); v = it{}; } }
int main(int c, char **) { it x = {1, strdup("a")}; maybe(x, c > 1); return 0; }
