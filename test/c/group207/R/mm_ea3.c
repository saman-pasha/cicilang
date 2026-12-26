int printf(const char *, ...);
_Bool g = 32767, h = -128, z; struct S { _Bool b; _Bool f : 1; unsigned u : 3; _Bool a[2]; } s; volatile _Bool vb; _Atomic _Bool ab;
int main(void) { printf("%d %d %d\n", g, h, z); int r1 = g++; int r2 = ++g; int r3 = z--; int r4 = --z; int r5 = z--; int r6 = --z; printf("%d %d %d %d %d %d | %d %d\n", r1, r2, r3, r4, r5, r6, g, z);
  s.b++; s.b++; s.f++; s.f++; s.f--; int r7 = s.f--; int r8 = --s.f; s.a[1]--; ++s.a[0]; s.u += 9; printf("%d %d %d %d %d %d %d\n", s.b, s.f, r7, r8, s.a[0], s.a[1], s.u);
  _Bool l = 0; _Bool *p = &l; (*p)--; printf("%d ", l); (*p)++; printf("%d ", l); (*p)--; printf("%d ", l); l += 5; printf("%d ", l); l -= 1; printf("%d ", l); l -= 1; printf("%d ", l); l <<= 3; printf("%d ", l); l >>= 1; printf("%d ", l); l ^= 6; printf("%d ", l); l *= 0.25; printf("%d\n", l);
  vb++; vb++; ab++; ab++; int q = ab--; int q2 = ab--; printf("%d %d %d %d\n", vb, ab, q, q2); unsigned char *raw = (unsigned char *)&g; printf("%d %d\n", raw[0], *(unsigned char *)&s.b); }
