#include <cstdlib>
#include <cstring>
struct it { int k; own char *str; };
static void set(it &v) noexcept { free(v.str); v = it{2, strdup("b")}; }
int main(int c, char **) { it x = {1, strdup("a")}; set(x); return 0; }
