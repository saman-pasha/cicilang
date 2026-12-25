extern "C" int printf(const char *, ...);
struct A { int a = 1; }; struct B { int b = 2; int arr[3] = {5, 6, 7}; }; struct D : A, B { int d = 4; };
static D gd, ga[2];
B &r4 = gd; void *v1 = &r4; void *v2 = &static_cast<B &>(ga[1]); int &e1 = r4.arr[1]; int *e2 = &r4.arr[2], *e3 = r4.arr; int *e4 = static_cast<B &>(ga[1]).arr + 1; const D *cd = static_cast<const D *>(static_cast<const B *>(&ga[1]));
B *up = ga; B *up1 = ga + 1; B *up2 = static_cast<B *>(&ga[1]); unsigned long u = reinterpret_cast<unsigned long>(static_cast<B *>(&gd)); A *ra = reinterpret_cast<A *>(static_cast<B *>(&gd));
struct Holder { B *p; const B &r; void *v; D *d; }; Holder h = {&gd, ga[0], static_cast<B *>(&gd), static_cast<D *>(&r4)};
int main() {
  char *base = (char *)&gd, *b1 = (char *)&ga[0];
  printf("%d %d %d %d %d %d %d\n", int((char *)v1 - base), int((char *)v2 - b1), e1, *e2, *e3, *e4, int((char *)cd - b1));
  printf("%d %d %d %d %d\n", int((char *)up - b1), int((char *)up1 - b1), int((char *)up2 - b1), int(u - (unsigned long)base), int((char *)ra - base));
  printf("%d %d %d %d\n", h.p->b, h.r.b, int((char *)h.v - base), h.d->d);
  return 0;
}
