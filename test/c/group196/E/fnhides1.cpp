#include <sys/stat.h>
#include <cstdio>
struct S { int a, b; }; int S(int x) { return x + 1; } namespace n { struct Q { int a, b; Q(int x, int y) : a(x), b(y) { } }; int Q(int x, int y) { return x * y; } }
int main() { struct stat st; int r = ::stat("/", &st), q = stat("/", &st); printf("%d %d %d %d %d %d\n", r, q, ::S(4), S(5), n::Q(3, 4), S_ISDIR(st.st_mode) ? 1 : 0); struct S s = { 1, 2 }; struct n::Q nq(5, 6); printf("%d %d\n", s.b, nq.b); }
