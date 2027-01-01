extern "C" int printf(const char *, ...);
struct A { int a = 1; }; struct B { int b = 2; virtual int vb() const { return b; } virtual ~B() {} }; struct Cc { int c = 3; };
struct D : A, B, Cc { int d = 4; int vb() const override { return d * 10; } };
struct E : Cc, D { int e = 5; };
static D gd; static E ge;
A *pa = &gd; B *pb = &gd; Cc *pc = &gd; const B &rb = gd; Cc &rc = gd;
B *tab[] = {&gd, &ge, nullptr}; Cc *ctab[] = {&gd, static_cast<D *>(&ge)};
struct Row { const char *n; B *b; const A *a; }; static const Row rows[] = {{"gd", &gd, &gd}, {"ge", &ge, &ge}};
D *down = static_cast<D *>(static_cast<B *>(&gd));
int *mem = &gd.b; int *mem2 = &static_cast<B &>(ge).b; const int *mem3 = &ge.D::c;
constexpr int A::*ma = &A::a;
template <B *P> int by() { return P->vb(); }
extern D xd; template <A &R> int ref() { return R.a; }
int main() {
  printf("%d %d %d %d %d\n", pa->a, pb->b, pc->c, rb.vb(), rc.c);
  for (B *p : tab) if (p) printf("%d ", p->vb());
  for (Cc *p : ctab) printf("%d ", p->c);
  for (auto &r : rows) printf("%s:%d,%d ", r.n, r.b->vb(), r.a->a);
  printf("\n%d %d %d %d %d\n", down->d, *mem, *mem2, *mem3, gd.*ma);
  static B *sl = &ge; static const Cc &sr = static_cast<D &>(ge);
  printf("%d %d %d\n", sl->vb(), sr.c, down == &gd);
  B *arr[3] = {&gd, &ge}; const B *cp = arr[1]; const E *back = static_cast<const E *>(cp);
  printf("%d %d %d %d\n", arr[0]->vb(), back->e, arr[2] == nullptr, cp == &ge);
  D *nd = nullptr; B *nb = nd; Cc *nc = nd; printf("%d %d\n", nb == nullptr, nc == nullptr);
  bool c = back->e > 3; B *cb = c ? static_cast<B *>(&gd) : &ge; const B *cb2 = c ? &ge : nullptr; printf("%d %d\n", cb->vb(), cb2->b);
  return 0;
}
