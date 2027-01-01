// a tag's derived object handed to a parameter of its empty base by value: no word of a value thrown away, and a call's effect kept
#include <cstdio>
struct in_t {}; struct fw_t : in_t {}; struct ra_t : fw_t {}; static int n;
int adv(in_t, int) { return 1; } int sl(in_t) { return 3; } int two(in_t, fw_t) { return 5; } ra_t mk() { n++; return ra_t(); }
template <class Tag> int go(Tag t) { return adv(t, 1); }
struct S { int m(fw_t) const { return 7; } S(in_t) {} };
int main() { ra_t r; const ra_t c = ra_t(); ra_t *p = &r; int a = go(r);
    a += sl(r); a += sl(c); a += sl(*p); a += sl(ra_t()); a += two(r, r);
    S s(r); a += s.m(r); a += sl(mk()); a += sl((n += 10, r));
    printf("%d %d\n", a, n); return 0; }
