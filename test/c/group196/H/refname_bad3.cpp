#include <cstdlib>
#include <cstring>
struct it { int k; own char *str; };
static void lose(it &v) noexcept { v = it{}; }
int main(int c, char **) { it x = {1, strdup("a")}; lose(x); return 0; }
