#include <cstdio>
#include <cstdlib>
#include <new>
#include <stdexcept>
struct bad { int k; bad() : k(1) { if (std::rand() < 0) throw std::runtime_error("x"); } }; struct two { int a; own char *s = nullptr; };
static int half(int n) { if (n % 2) throw std::runtime_error("odd"); return n / 2; }
static int loud(int n) { own int *p = (int *)malloc(sizeof(int)); if (!p) return 0; *p = half(n); int r = *p; free(p); return r; }
int main() { return loud(8) - 4; }
