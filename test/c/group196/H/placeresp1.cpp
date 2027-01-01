// a place in an array member of what a reference or a pointer names, given back (1.6.214)
#include <cstdio>
struct Arena { char buf[64]; int used = 0; };
static char *put(Arena &a, int n) { return a.buf + n; }
static char *row(Arena *a, int n) { return a[n].buf; }
int main() { Arena *a = new Arena(); char *q = put(*a, 3); q[0] = 1; std::printf("%d\n", q[0]); Arena b; char *r = row(&b, 0); r[1] = 4; std::printf("%d\n", b.buf[1]); delete a; return 0; }
