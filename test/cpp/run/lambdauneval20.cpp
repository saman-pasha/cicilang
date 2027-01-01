#include <cstdio>
struct S { int m = 1;
  int f() { auto o = [] { using T = decltype([] { return 1; }); return (int)sizeof(T); }; return o(); }
  int g() { return (int)sizeof([this] { return m; }); }
  int h() { auto o = [this] { return (int)sizeof([this] { return m; }) + (int)sizeof([=] { return m; }); }; return o(); } };
int main() { S s; std::printf("%d %d %d\n", s.f(), s.g(), s.h()); return 0; }
