// LAMBDAS CALLED WHERE THEY STAND THAT NAME A MEMBER (1.6.219)
struct S { int m = 5; int g() { return m; }
  int f6() { return [] { return m; }(); }
  int f7() { return [] { return g(); }(); }
  int f8() { int r = [] { return m + 1; }(); return r; }
  int f9() { return [&] { return [] { return m; }(); }(); }
  int f10() { return [=] { return [] { return this->m; }(); }(); }
  int f11() { [] { m = 1; }(); return 1; }
  int f12() { [](int x) { m = x; }(3); return 1; }
  int f13() { [](int x) { return [&x] { m = x; }(); }(3); return 1; }
};
int main() { S s; return s.f6(); }
