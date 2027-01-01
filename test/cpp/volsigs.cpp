// volsigs.cpp -- C++20's volatile parameter, volatile result and a used assignment's result to a volatile object, and the forms that
// say nothing: an assignment that a statement, a for's init or step, a comma's left operand or a cast to void throws away, and
// a compound assignment (1.6.183; -Wdeprecated-volatile)
volatile int g;
volatile int r1(void);
void p1(volatile int a);
void p2(volatile int a) { (void)a; }
int f(volatile int *p, volatile int &q) {
  int x = (g = 3);
  g += 2;
  g |= 1;
  g &= 1;
  g ^= 1;
  *p -= 1;
  q *= 2;
  int y = (q = 4) + 1;
  g = 5;
  x = g = 6;
  if ((g = 7)) x++;
  return x + y;
}
volatile int r2(void) { return 0; }
struct S { volatile int m; } s;
void h() { s.m += 1; auto [k] = s; (void)k; }
volatile int both(volatile int a, volatile char b);
volatile int both2(volatile int a) { return a; }
int main2() { return both2(1); }
int c2;
int f2() {
  (g = 1, c2 = 2);
  (void)(g = 2);
  c2 ? (g = 3) : (g = 4);
  for (g = 5; c2; g = 6) c2--;
  int z = (g += 1);
  static_cast<void>(g = 7);
  (g = 8);
  return g = 9;
}
void h2(int);
void k2() { h2(g = 10); }
int cm0();
volatile int gv;
int cm1() { int y = (cm0(), gv = 1); return y; }
void pv(volatile int *p);
volatile int *rv();
void pv(volatile int *p) { (void)p; }
volatile int *rv() { return &gv; }
volatile int gw;
int cz();
void pq(int *volatile p);
int *volatile rq();
void pq(int *volatile p) { (void)p; }
void cm2() { cz(), gw = 2; }
void cm3() { (cz(), gw = 3); }
void cm4() { for (cz(), gw = 4; ; ) break; }
void a1() { (void)(cz(), gw = 5); }
void a2() { static_cast<void>((gw = 6, cz())); }
void a3() { gw = 7, cz(); }
void a4() { (gw = 8, gw = 9); }
void a5() { for (;; cz(), gw = 1) break; }
typedef int *IP;
void a6(volatile IP p);
void a7(const volatile int *volatile p);
void a8(volatile int a[3]);
