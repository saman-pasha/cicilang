struct S { int a[2]; int *p; struct { int q; } in; };
int garr[3];
int f(struct S *s, struct S t) {
  int r = 0;
  if (s->a == 0) r++;
  if (&s->p != 0) r++;
  if (!s->a) r++;
  if (t.a) r++;
  if (&t.p == 0) r++;
  if (&s->in.q == (void *)0) r++;
  if (garr != 0) r++;
  if (&garr[1] == 0) r++;
  if (s->a) r++;
  if (&s->a[0] == 0) r++;
  if (&s->p) r++;
  while (s->a && r) r--;
  return r;
}
