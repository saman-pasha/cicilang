// ... the name's own line in a statement of several, and a member of a base (1.6.218)
struct B { int b; };
struct S : B {
  int a; int m();
  int f1() {
    auto l = [=](int x) {
      return x
        + b
        + a; };
    return l(1); }
  int f2() { int n = 2; auto l = [=] {
      if (n)
        m();
      return n; };
    return l(); }
};
int main() { S s; return s.f1(); }
