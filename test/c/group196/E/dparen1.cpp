// 1.6.196: decltype(auto) d = (o); is decltype((o)) d = o;: the parentheses of a name are its own
#include <cstdio>
int o = 1, arr[3] = {1, 2, 3};
struct S { int v; } s{5};
S *ps = &s; int &rf() { return o; } const int kc = 4;
namespace n { int m = 7; decltype(auto) nm = (m); }
decltype(auto) gd = (o);
decltype(auto) ge = o;
decltype(auto) gf = arr[1];
decltype(auto) gs = (s.v); decltype(auto) gt = s.v;
decltype(auto) gc = (kc);
int &gp = s.v;
decltype(auto) gq = (n::m);
decltype(auto) gsum = (o) + 1;
int main() {
  decltype(auto) d = (o); d++; gd++; printf("%d\n", o);
  int k = 4; decltype(auto) e = (k); e = 9; decltype(auto) c = k; c = 1; printf("%d %d\n", k, c);
  gf = 20; gs = 50; gt = 60; printf("%d %d %d %d\n", arr[1], s.v, gt, gc); gp = 70; gq = 8; n::nm++; printf("%d %d %d\n", s.v, n::m, gsum);
  ge = 100; printf("%d\n", o);
  decltype(auto) f = (s.v); f = 1; decltype(auto) g = s.v; g = 2; decltype(auto) h = rf(); h = 33; printf("%d %d %d\n", s.v, g, o);
  decltype(auto) sum = (k) + (o); decltype(auto) sm2 = (k + o); sum++; sm2++; printf("%d %d\n", sum, sm2);
  static decltype(auto) st = (k); st = 77; printf("%d\n", k);
  for (decltype(auto) i = (k); i < 80; i++) { } printf("%d\n", k);
  if (decltype(auto) z = (k); z) z = 5; printf("%d\n", k);
  const int q = 3; decltype(auto) cq = (q); printf("%d %d\n", cq, (int) sizeof(cq));
  auto l = [&k]() { decltype(auto) r = (k); r = 6; }; l(); printf("%d\n", k);
}
