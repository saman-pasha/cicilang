int printf(const char *, ...);
void *_NSConcreteStackBlock[32]; void *_NSConcreteGlobalBlock[32];
typedef int (^B)(int);
struct H { B b; int n; };
static B pick(B a, B b, int w) { return w ? a : b; }
int main(void) {
  int k = 2;
  printf("%d\n", ^{ return 7; }());
  printf("%d\n", ^(int x) { return x * k; }(4));
  struct H h = {^(int x) { return x - k; }, 3};
  printf("%d\n", h.b(h.n));
  B bs[2] = {^(int x) { return x + 1; }, ^(int x) { return x + k; }};
  for (int i = 0; i < 2; i++) printf("%d\n", bs[i](10));
  printf("%d\n", pick(bs[0], bs[1], 0)(20));
  B *pb = &bs[1]; printf("%d\n", (*pb)(1)); printf("%d\n", pb[-1](1));
  static int st = 5; st++;
  int (^s)(void) = ^{ return st++ + k; }; s(); printf("%d %d\n", s(), st);
  int (^nest)(int) = ^(int a) { int (^in)(int) = ^(int b) { return a * b + k; }; return in(3); };
  printf("%d\n", nest(5));
  const char *(^str)(void) = ^const char *{ return "text"; }; printf("%s\n", str());
  if (str) { int z = k + 1; B q = ^(int x) { switch (x) { case 1: return z; default: break; } for (;;) { if (x > 3) return x; x++; } }; printf("%d %d\n", q(1), q(2)); }
  return 0;
}
