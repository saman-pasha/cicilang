extern "C" int printf(const char *, ...);
struct A { int a = 1; }; struct B { int b = 2; }; struct D : A, B { int d = 4; }; struct V : D { virtual int f() { return b; } };
static D gd; static V gv;
const B &r1 = static_cast<const B &>(gd); const B &r2 = static_cast<D &>(gd); B &r3 = (B &)gd; B &r4 = gd; D &r5 = static_cast<D &>(r4); const int &r6 = static_cast<B &>(gd).b; B &r7 = static_cast<D &>(gv);
B *p1 = &static_cast<B &>(gd), *p2 = (B *)&gd, *p3 = static_cast<B *>(&gd), *p4 = &(B &)gd; D *p5 = static_cast<D *>(p1), *p6 = static_cast<D *>(static_cast<B *>(&gd)); int *p7 = &static_cast<B &>(gd).b, *p8 = &((B &)gd).b;
B *p9 = &gv; void *p10 = static_cast<B *>(&gv); const char *p11 = reinterpret_cast<const char *>(static_cast<B *>(&gd));
int f() {
  static const B &s1 = static_cast<const B &>(gd); static const B &s2 = static_cast<D &>(gd); static B &s3 = (B &)gd; static B &s4 = gd; static const int &s6 = static_cast<B &>(gd).b; static B &s7 = static_cast<D &>(gv);
  static B *t1 = &static_cast<B &>(gd), *t2 = (B *)&gd, *t3 = static_cast<B *>(&gd); static D *t6 = static_cast<D *>(static_cast<B *>(&gd)); static int *t7 = &static_cast<B &>(gd).b;
  return printf("%d %d %d %d %d %d %d %d %d %d %d\n", s1.b, s2.b, s3.b, s4.b, s6, s7.b, t1->b, t2->b, t3->b, t6->d, *t7);
}
int main() {
  printf("%d %d %d %d %d %d %d\n", r1.b, r2.b, r3.b, r4.b, r5.d, r6, r7.b);
  printf("%d %d %d %d %d %d %d %d\n", p1->b, p2->b, p3->b, p4->b, p5->d, p6->d, *p7, *p8);
  printf("%d %d %d\n", p9->b, static_cast<B *>(p10)->b, int(p11 - reinterpret_cast<const char *>(&gd)));
  gd.b = 7; printf("%d %d %d\n", r1.b, r6, *p7); f();
  return 0;
}
