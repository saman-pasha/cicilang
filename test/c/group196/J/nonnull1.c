/* a member's address and a member array beside a null pointer, and two arrays compared */
struct S { int x, y; int m[3]; struct S *n; } s, *p; int f(void); int a[2], b[2];
int g(void) {
  int r = 0;
  if (&s.y) r++;
  if (&p->x == 0) r++;
  if (!&s.n->x) r++;
  if (s.m) r++;
  if (p->m != 0) r++;
  if (&f != 0) r++;
  if (&a[1] == 0) r++;
  if (a == b) r++;
  if (a < b) r++;
  if (&s.m != 0) r++;
  return r;
}
int d = &s.y == 0; int e = !&s.y; int h = 3 == 3; int k = a == a;
