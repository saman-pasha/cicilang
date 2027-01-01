extern "C" int printf(const char *, ...);
struct A { int a = 1; }; struct B { int b = 2; int *o; }; struct D : A, B { int d = 4; };
static D gd; static D *gp = &gd;
void *v1 = (B *)&gd; const void *v2 = static_cast<const B *>(&gd); A *v3 = reinterpret_cast<A *>(static_cast<B *>(&gd)); B *v4 = reinterpret_cast<B *>(&gd);
int *q0 = &static_cast<B &>(gd).b;
int by_ref(D &r) { int *q = &static_cast<B &>(r).b; return *q; }
int by_cast(D &r) { int *q = &((B &)r).b; *q += 1; return r.b; }
int by_ptr(D *r) { int *q = &((B &)*r).b; return *q; }
int by_local() { D d; int *q = &static_cast<B &>(d).b; int x = 8; static_cast<B &>(d).o = &x; return *q + *d.o; }
int by_static() { static int *q = &static_cast<B &>(gd).b; int *p; p = &static_cast<B &>(gd).b; return *q + *p; }
int *out(D &r) { return &static_cast<B &>(r).b; }
int main() {
  char *base = (char *)&gd;
  printf("%d %d %d %d\n", int((char *)v1 - base), int((const char *)v2 - base), int((char *)v3 - base), int((char *)v4 - base));
  D d; printf("%d %d %d %d %d %d %d\n", by_ref(d), by_cast(d), by_ptr(&d), by_local(), by_static(), *out(d), *q0 + gp->d);
  return 0;
}
