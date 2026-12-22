extern "C" int printf(const char *, ...);
typedef float f2 __attribute__((ext_vector_type(2)));
typedef float f4 __attribute__((ext_vector_type(4)));
typedef int i4 __attribute__((ext_vector_type(4)));
struct S { f4 v; i4 w; } s, t[3]; int n; struct S *f(void) { n++; return &s; } int k(void) { n += 10; return 1; }
int main(void) {
  f2 w = {1, 2}; f()->v.xy += w; f()->v.zw = w; f()->v.wx *= 2; printf("%g %g %g %g %d\n", (double)s.v.x, (double)s.v.y, (double)s.v.z, (double)s.v.w, n);
  int i = 0; t[i++].v.xy += w; t[i].v.yz -= w; t[k()].w.hi |= 5; t[i++].w.even ^= 3; printf("%g %g %d %d %d %d\n", (double)t[0].v.x, (double)t[1].v.z, t[1].w.w, t[1].w.x, i, n);
  f4 a[2] = {{1, 2, 3, 4}, {5, 6, 7, 8}}, *p = a; f2 r = ((*p++).xy += w); (*p).lo /= w; printf("%g %g %g %g %d\n", (double)r.x, (double)r.y, (double)a[1].x, (double)a[1].y, (int)(p - a));
  for (int j = 0; j < 3; j++) { f4 *f = a; (f += j == 2)->xy += j; } printf("%g %g\n", (double)a[0].x, (double)a[1].x);
  return 0;
}
