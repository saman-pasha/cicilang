#define D(c, m, k) __attribute__((diagnose_if(c, m, k)))
int f(int x) D(x > 5, "too big", "warning") D(x < 0, "negative", "warning");
int *g(int x, const char *p) __attribute__((diagnose_if(x == 1, "one", "error"), diagnose_if(!p, "null", "error")));
int h(int a, int b) __attribute__((diagnose_if(a > b, "order", "warning")));
void v(void) __attribute__((diagnose_if(1, "always", "warning")));
int e(double d) __attribute__((diagnose_if(d > 1.5, "dbl", "warning")));
enum { E = 7 };
int t(unsigned char c) __attribute__((diagnose_if(c == 1, "wrapped", "warning")));
int main(int argc, char **argv) {
  f(9); f(-1); f(argc); f(E);
  g(1, "a");
  g(2, 0);
  g(argc, *argv);
  h(3, 2), h(2, 3);
  v();
  e(2); e(1);
  t(257);
  if (0) f(10);
  return 0;
}
