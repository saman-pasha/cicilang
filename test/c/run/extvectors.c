/* extvectors.c -- clang's ext_vector_type and its swizzles, as clang builds them (1.6.165): an element by its name, x, y, z, w
   or r, g, b, a, or s and a hex digit, as a value and as a place, and several elements as a vector of them -- a reversed
   order, a repeated element, lo, hi, even and odd --, which a value of their count is assigned to where no element repeats,
   a compound assignment too;
   __has_feature(attribute_ext_vector_type) answers 1. Built as C and as C++. It was `not lowered yet: no_member(x, ...)'. */
#include <stdio.h>
typedef float float4 __attribute__((ext_vector_type(4)));
typedef double double2 __attribute__((ext_vector_type(2)));
typedef int int8v __attribute__((ext_vector_type(8)));
typedef unsigned char uchar16 __attribute__((ext_vector_type(16)));
static float4 make(float a) { float4 r = {a, a + 1, a + 2, a + 3}; return r; }
static float dot3(float4 a, float4 b) { float4 p = a * b; return p.x + p.y + p.z; }
int main(void) {
    float4 v = make(1.0f);
    v.x = 10.0f;
    v.w += 5.0f;
    v.y = 20.0f;
    v.s2 *= 3.0f;
    float4 c = v.rgba + v.bgra;
    float4 r = v.wzyx;
    float4 xx = v.xxyy;
    double2 d = {1.5, 2.5};
    int8v e = {0, 1, 2, 3, 4, 5, 6, 7};
    uchar16 u = {0};
    u.sF = 9; u.s0 = 3;
    int8v back = e.s76543210;
    printf("%g %g %g %g\n", v.x, v.y, v.z, v.w);
    printf("%g %g %g %g\n", c.r, c.g, c.b, c.a);
    printf("%g %g %g %g %g %g\n", r.x, r.w, xx.y, xx.z, d.y, d.x);
    printf("%d %d %d %d %d\n", e.s7, e.hi.x, e.odd.w, back.s0, e.lo.y + e.even.z);
    printf("%d %d %d %d\n", (int)u.s0, (int)u.sf, (int)sizeof(e.hi), (int)sizeof(v.xy));
    printf("%g %d\n", dot3(v, make(1.0f)), __has_feature(attribute_ext_vector_type));
    typedef float f2 __attribute__((ext_vector_type(2)));
    typedef int i4v __attribute__((ext_vector_type(4)));
    f2 w = {5, 6};
    v.xy = w;
    v.wz = w * 10.0f;
    f2 got = (v.yx = w + 1.0f);
    i4v q = {40, 41, 42, 43};
    e.hi = q;
    e.even = q * 2;
    printf("%g %g %g %g %g %g\n", v.x, v.y, v.z, v.w, got.x, got.y);
    printf("%d %d %d %d %d %d %d %d\n", e.s0, e.s1, e.s2, e.s3, e.s4, e.s5, e.s6, e.s7);
    typedef int i2v __attribute__((ext_vector_type(2)));
    struct held { float4 v; } hs = {{1, 1, 1, 1}};
    i2v t = {1, 2};
    v.xy += w;                      /* a compound assignment to several elements */
    v.wz *= w;
    v.yx -= 1.0f;
    q.hi <<= t;
    q.even |= t;
    hs.v.zw += w;
    f2 quot = (v.xy /= w);
    printf("%g %g %g %g %g %g\n", v.x, v.y, v.z, v.w, quot.x, quot.y);
    printf("%d %d %d %d %g %g\n", q.x, q.y, q.z, q.w, hs.v.z, hs.v.w);
    return 0;
}
