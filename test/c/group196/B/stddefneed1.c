#include <sys/types.h>
#include <string.h>
typedef unsigned short wchar_t;
typedef long ptrdiff_t;
typedef struct { int a; } max_align_t;
static int offsetof(int x) { return x; }
int main(void) { wchar_t w = 65535; w++; size_t n = strlen("abc"); ptrdiff_t p = 3; max_align_t m = { offsetof(0) }; return w + (int)n - (int)p + m.a; }
