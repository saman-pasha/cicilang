#include <stdio.h>
typedef float vec4[4]; typedef vec4 mat4[4]; typedef unsigned char uuid_t[16]; typedef volatile int VA[2];
static float tr(const mat4 m) { return m[0][0] + m[1][1] + m[2][2] + m[3][3]; }
static float dot(const vec4 a, const vec4 b) { float s = 0; for (int i = 0; i < 4; i++) s += a[i] * b[i]; return s; }
static int sum(const uuid_t u) { int s = 0; for (int i = 0; i < 16; i++) s += u[i]; return s; }
static const vec4 axis[2] = {{1, 0, 0, 0}, {0, 1, 0, 0}};
struct R { const vec4 k; mat4 m; };
int main(void) {
  mat4 m = {{1, 2, 3, 4}, {5, 6, 7, 8}, {9, 1, 2, 3}, {4, 5, 6, 7}};
  vec4 a = {1, 2, 3, 4};
  uuid_t u = {1, 2, 3};
  const vec4 c = {2, 2, 2, 2};
  VA x; x[0] = 5; x[1] = 6;
  volatile vec4 q = {1, 2}; q[2] = 4;
  const float *p = c; const vec4 *pp = &c; const vec4 *pa = &a;
  struct R r = {{1, 2, 3, 4}, {{1}}};
  printf("%g %g %g %d %g %d %g %g %g %g %zu\n", tr((const vec4 *)m), dot(a, c), dot(axis[0], a), sum(u), p[1] + (*pp)[2] + (*pa)[3], x[0] + x[1], q[2], r.k[3], r.m[0][0], dot(m[0], r.k), sizeof c);
  printf("%d %d\n", _Generic(c, const float *: 1, float *: 2, default: 3), _Generic(&a, vec4 *: 1, const vec4 *: 2, default: 3));
  return 0;
}
