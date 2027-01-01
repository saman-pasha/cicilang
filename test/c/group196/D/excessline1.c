int f(void);
struct S { int a; int b; };
int k;
void g(void) {
  int x[2] = {
    1, 2,
    f(),
    k
  };
  struct S s[2] = {
    { 1, k },
    { 1, k,
      k }
  };
  struct S t = { 1, 2,
     f() };
  int m[3][2] = {
    { k, f(), k },
    { k, f(), 
      k },
    { k, f() } };
  (void)x; (void)s; (void)t; (void)m;
}
