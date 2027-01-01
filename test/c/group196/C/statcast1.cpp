struct A { int a; }; struct B : A { int b; }; struct C { int c; };
int main() { int i = 0; int *ip = &i; long *lp = static_cast<long *>(ip); (void)lp; A *a = 0; B *b = static_cast<B *>(a); a = static_cast<A *>(b);
  C *c = static_cast<C *>(a); void *v = static_cast<void *>(ip); ip = static_cast<int *>(v); const int *ci = static_cast<const int *>(ip); int (*f)() = static_cast<int (*)()>(v);
  ip = static_cast<int *>(ci); char *q = static_cast<char *>("x"); int **pp = static_cast<int **>(&ip); const int *const *cpp = static_cast<const int *const *>(pp); ip = static_cast<int *>(nullptr); ip = static_cast<int *>(0); ip = static_cast<int *>(5); unsigned *u = static_cast<unsigned *>(ip); (void)c; (void)f; (void)q; (void)cpp; (void)u; (void)v; }
