__attribute__((warn_unused_result)) int f(void);
__attribute__((const)) int k(int);
__attribute__((pure)) long pu(int);
int g(void);
struct [[nodiscard("w")]] S { int a; }; struct S s(void);
#define DO f()
#define DK k(1)
#define ID(x) x
#define SE ({ f(); })
#define SG ({ g(); 5; })
#define BOTH (f(), g())
#define TY s()
#define ARG(x) (x, 1)
void a(int c) {
  DO;
  DK;
  ID(f());
  ID(k(1));
  SE;
  SG;
  BOTH;
  TY;
  ID(s());
  ARG(f());
  ARG(k(2));
  c ?: f();
  c ?: k(3);
  f() ?: c;
  _Generic(c, int: f(), default: 0);
  __builtin_choose_expr(1, f(), 0);
  for (f(); c; f()) ;
  for (k(1); c; k(2)) g();
  if (f(), c) g();
  while (f(), c) g();
  int x = (f(), 1);
  x = (k(1), 2);
  switch (c) { case 1: f(); break; default: k(1); }
  l: f();
  if (c) f(); else k(1);
  do f(); while (0);
  (void)(f(), 2);
  (void)(f(), k(1));
  ((f()));
  (f(), 0);
  (0, f());
  (int)(long)f();
  (long)pu(1);
  (_Bool)f();
  c && (f(), c);
  ({ int z = 3; z; });
  ({ int z = f(); (void)z; });
  ({ l2: f(); });
  sizeof(f());
  return;
}
int fa(int) __attribute__((warn_unused_result));
struct H { int (*q)(int) __attribute__((warn_unused_result)); };
#define TWO(a, b) a, b
#define IN2(x) ID(x)
#define HQ(h) (h)->q(1)
void b(struct H *h) {
  fa(fa(1)),
    fa(2);
  IN2(fa(1));
  TWO(fa(1), fa(2));
  HQ(h);
  ID(DO);
  h
    ->q(2);
  ID(h->q(fa(3)));
}
