int printf(const char *, ...); int puts(const char *);
struct p1 { int x1; };
int go1(void) { struct p1 a1 = { 1 }; { struct p1 { int x1; } b1; b1 = a1; struct p1 *q1 = &a1; return b1.x1; } }
int go2(void) { struct p2 { int x2; }; struct p2 a2 = { 1 }; { struct p2 { int x2; } b2; b2 = a2; struct p2 *q2 = &a2; return b2.x2; } }
int f3(void) { struct p3 { int x3; } a3 = { 1 }; return a3.x3; }
int go3(void) { struct p3 { int x3; } b3 = { 2 }; return f3() + b3.x3; }
struct p4 { int x4; };
int go4(void) { struct p4 a4 = { 1 }; { struct p4 { int y4; } b4; b4 = a4; return b4.y4; } }
int x5; int a5[3]; int f5(int); struct s5 { int k5; } st5;
void g5(void) {
  auto *p5 = &x5;
  auto *q5 = a5;
  auto *r5 = f5;
  auto **pp5 = &p5;
  auto *const cp5 = &x5;
  auto const *kp5 = &x5;
  auto *y5 = 5;
  auto *z5 = &st5, w5 = st5;
  auto m5 = 1, *n5 = &m5;
  char *c1_5 = p5;
  char *c2_5 = q5;
  char *c3_5 = r5;
  char *c4_5 = pp5;
  char *c5_5 = cp5;
  char *c6_5 = kp5;
  char *c7_5 = z5;
  char *c8_5 = n5;
  auto u5 = 1, *v5 = &st5;
}
auto *gp5 = &x5;
static auto *sp5 = a5;
void f6(int x6) {
  [[maybe_unused6]];
  [[deprecated6]];
  [[nodiscard6]];
  [[noreturn6]];
  [[gnu6::unused6]];
  [[gnu6::hot6]];
  [[fallthrough6]];
  [[maybe_unused6]] x6++;
  [[deprecated6]] return;
  [[nodiscard6]] f6(1);
  [[gnu6::cold6]] f6(1);
  [[clang6::nomerge6]] f6(1);
  [[maybe_unused6]] { x6++; }
  [[nodiscard6]] if (x6) x6++;
  [[maybe_unused6]] L6: x6++;
  [[unsequenced6]];
  switch (x6) { case 1: x6++; [[fallthrough6]]; case 2: [[fallthrough6]]; }
  if (x6) { [[fallthrough6]]; }
}
int main(void) { return 0; }
