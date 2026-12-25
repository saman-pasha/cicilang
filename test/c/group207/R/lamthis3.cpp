// GENERIC LAMBDAS IN A MEMBER FUNCTION THAT NEED NO `THIS' (1.6.219)
struct S { int m = 1; static int h(int x) { return x + 1; } static int k;
  int f2() { auto l = [](auto x) { return h(x) + k; }; return l(1); }
  int f4() { auto l = [](auto x) { int m = x; return m; }; return l(2); }
  int f5() { auto l = [](auto m) { return m; }; return l(3); }
  int f6() { auto l = [](auto x) { return sizeof(m) + x; }; return l(4); }
  int f7() { auto l = [](auto x) { return x.m; }; return l(*this); }
  int f8() { auto l = [this](auto x) { return [this, x] { return m + x; }(); }; return l(6); }
};
int S::k = 5;
extern "C" int printf(const char *, ...);
int main() { S s; printf("%d %d %d %d %d %d\n", s.f2(), s.f4(), s.f5(), s.f6(), s.f7(), s.f8()); return 0; }
