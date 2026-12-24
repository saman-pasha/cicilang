typedef long My; struct Fo { int a; } fo; enum En { e1 };
void h(int *); void h2(struct Fo *, enum En *, const struct Fo &); void h3(My *, int, En); struct S { void m(struct Fo *, My); S(struct Fo *); void t() { struct Fo l; m(l, 1); } };
void f(My m, struct Fo l, const My *cm) {
  h(m);
  h(&m);
  h2(&l, &l, l);
  h2(m, 0, l);
  h3(&l, 0, e1);
  h3(cm, 0, e1);
  h3(0, 0, 1);
  h3(0, l, e1);
  S s(l);
  S s2(&l), s3(&s2);
  s2.m(&l, l);
  s2.m(&m, 1);
  s2.m(l,
       2);
  h2(&l, 0, h);
}
