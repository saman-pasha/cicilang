// ... under C++'s casts
#include <cstdio>
struct Arena { char buf[64]; };
static unsigned char *raw(Arena *a) { return reinterpret_cast<unsigned char *>(a->buf); }
int main() { Arena *a = new Arena(); unsigned char *q = raw(a); q[0] = 1; delete a; std::printf("%d\n", q[0]); return 0; }
