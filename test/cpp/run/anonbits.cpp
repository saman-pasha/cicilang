#include <stdio.h>
static union { int a : 3; unsigned b : 5; int w; };
namespace n { static union { unsigned f : 2; unsigned g; }; int get() { g = 0; f = 3; return (int)f + (int)(g & 3u); } }
int shadow() { int a = 50; { int b = 60; return a + b; } }
int main() {
    union { unsigned lo : 4; unsigned hi; };
    hi = 0; lo = 9;
    w = 0; a = 3; b = 17;
    int r1 = lo;
    { int lo = 70; r1 += lo; }
    lo += 2; ++lo;
    printf("%d %u %u %u %d %d %d\n", a, b, lo, hi & 15u, r1, n::get(), shadow());
    return 0;
}
