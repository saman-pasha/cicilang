extern "C" int printf(const char *, ...);
typedef int i3 __attribute__((ext_vector_type(3))); typedef int i5 __attribute__((ext_vector_type(5))); typedef int i4 __attribute__((ext_vector_type(4))); typedef int i2 __attribute__((ext_vector_type(2))); typedef double d3 __attribute__((ext_vector_type(3)));
int main(void) {
  i3 a = {1, 2, 3}; printf("%d %d %d %d\n", a.lo.x, a.lo.y, a.hi.x, (int)sizeof a.hi); printf("%d %d %d %d\n", a.even.x, a.even.y, a.odd.x, (int)sizeof a.odd);
  i5 b = {1, 2, 3, 4, 5}; printf("%d %d %d %d\n", b.lo.x, b.lo.z, b.hi.x, b.hi.y); printf("%d %d %d\n", b.even.z, b.odd.y, (int)sizeof b.lo);
  i4 c = {1, 2, 3, 4}; printf("%d %d\n", c.hi.hi, c.lo.lo);
  i2 z = {7, 8}; a.lo = z; printf("%d %d %d\n", a.x, a.y, a.z); a.hi = z; printf("%d %d %d\n", a.x, a.y, a.z); a.odd = i2{20, 30}; printf("%d %d %d\n", a.x, a.y, a.z); a.lo += z; printf("%d %d %d\n", a.x, a.y, a.z);
  d3 d = {1.5, 2.5, 3.5}; d.even *= 2; printf("%g %g %g\n", d.x, d.y, d.hi.x); struct { int lo, hi; } s = {4, 5}; printf("%d\n", s.lo + s.hi);
  return 0;
}
