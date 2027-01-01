// C++20's `[=]' that captures `this' for a member is deprecated (1.6.218; [depr.capture.this]): clang++'s warning at the first use of the object, with the note of the default; a static
// member, a name of the lambda's own, an operand that is not evaluated and an explicit capture say none
struct S {
  int a; int m(); static int s(); static int q;
  int f1() { auto l = [=] { return a; }; return l(); }
  int f2() { auto l = [=] {
      int x = 1;
      return x + a
        + m() + this->a; }; return l(); }
  int f3() { auto l = [=] { return s() + q; }; return l(); }
  int f4() { auto l = [=] { auto k = [=] { return a; }; return k(); }; return l(); }
  int f5() { auto l = [&] { auto k = [=] { return a; }; return k(); }; return l(); }
  int f6() { auto l = [=, this] { return a; }; return l(); }
  int f7() { auto l = [=, *this] { return a; }; return l(); }
  int f9() { auto l = [=] { return sizeof(a); }; return l(); }
  int f10() { auto l = [=](auto x) { return a + x; }; return l(1); }
  int f11() { return [=]() mutable { return m(); }(); }
  int f12() { auto l = [=] { int a = 2; return a; }; return l(); }
  int f13(int a) { auto l = [=] { return a; }; return l(); }
  void f14() { auto l = [=] { a = 2; m(); }; l(); }
};
int main() { S s{1}; return s.f1(); }
