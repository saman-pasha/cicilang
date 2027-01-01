/* two calls of one memory function on a line, each by its own name (1.6.196) */
#include <cstring>
int f(int *p, int *q) { memset(p, 0, sizeof(p)); __builtin_memset(q, 0, sizeof(q)); return 0; }
int g(int *p, int *q) { __builtin_memset(q, 0, sizeof(q)); memset(p, 0, sizeof(p)); return 0; }
void h(char *p) {
  memset(p, 0, sizeof(p)); __builtin_memset(p, 0, sizeof(p));
  __builtin_memset(p, 0, sizeof(p)); memset(p, 0, sizeof(p));
}
int main() { return 0; }
