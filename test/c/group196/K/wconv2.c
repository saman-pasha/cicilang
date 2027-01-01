struct S { int b3 : 3; unsigned u5 : 5; short h; float f; char c; };
enum E { A, B, C }; enum N { M1 = -1, P1 };
char r1(int i) { return i; }
unsigned r2(int i) { return i; }
float r3(double d) { return d; }
int r4(void) { return 3.0f; }
int g1 = 1u;
unsigned g2 = -1;
static float g3 = 0.1;
char g4[2] = {1, 200};
void b(struct S *s, int i, unsigned u, enum E e, enum N n) {
  s->b3 = i;
  s->u5 = i;
  s->u5 = u;
  s->h = i;
  s->f = 1.1;
  i = s->u5;
  u = s->b3;
  s->c = s->u5;
  i = e;
  u = e;
  u = n;
  e = i;
  e = u;
  e = B;
  i = n;
  struct S t = {i, u, i, i, i};
  int a[2] = {u, 3.5f * i};
  short sa[] = {i, 1, i};
  char c = 'a' + i;
  c = 'a';
  c = i == 2;
  c = !i;
  i = a[u];
  a[0] = u;
  i = *a;
  i = s->c;
  struct S v = (struct S){.h = i, .c = i};
  (void)t; (void)sa; (void)v;
  for (unsigned k = i; k < 10; k += i) i = k;
  for (int k = u; ; k = u) { switch (u) { case 1: break; } }
  do { i = u; } while (u);
}
void ptr(int *p, unsigned u, int i, char *q) {
  int d = p - &p[1];
  p = p + u;
  p += u;
  char c = p - &p[2];
  _Bool b = i;
  b = u;
  i = b;
  u = b;
  c = b;
  c = *q++;
  c = *q + 1;
  i = __builtin_strlen(q);
  (void)d; (void)c;
}
int cmp(int i, unsigned u, long l, float f, unsigned char c) {
  int r = i < u;
  r += (i + u) < 3;
  r = l < u;
  r = c < i;
  r = f < i;
  r = i == 'a';
  r = c == (char)i;
  r = (l < f) + (l + f > 1);
  return r;
}
long w(void) { int x = 1; unsigned y = 2; long z = x + y; unsigned long q = x + y; q = x * 2l; q = x; z = x; return y; }
