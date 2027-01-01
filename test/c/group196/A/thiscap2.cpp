// ... and before C++20 `[=, this]' is a C++20 extension, said once where it is written, a template's too (1.6.218)
struct S { int a;
  int f6() { auto l = [=, this] { return a; }; return l(); }
  int f7() { auto l = [=,
    this] { auto k = [=, this] { return a; }; return k(); }; return l(); }
  int f8() { auto l = [=] { return a; }; auto k = [&, this] { return a; }; return l() + k(); }
  template <class T> int g(T t) { auto l = [=, this] { return a + t; }; return l(); } };
int main() { S s{1}; return s.g(1) + s.g(2L) + s.f7(); }
