// ... through a reference parameter, read after the object's delete
#include <cstdio>
struct Arena { char buf[64]; int used = 0; };
static char *put(Arena &a, int n) { return a.buf + n; }
int main() { Arena *a = new Arena(); char *q = put(*a, 3); delete a; q[0] = 1; std::printf("%d\n", q[0]); return 0; }
