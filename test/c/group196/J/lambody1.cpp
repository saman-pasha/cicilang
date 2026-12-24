// a closure's returns, a block's class's private constructor and destructor, a using in a member's body (1.6.214)
struct S { int a; int *b; };
namespace N1 { int f(); }
int f1(int p, int *q) {
  auto l = [=]() mutable { return; return 1; };
  auto l2 = [=]() mutable { int &&r = p; return 1; };
  auto l3 = [=]() mutable { S &r = q; return 1; };
  auto l4 = [=]() mutable { return 1; return 1.5; };
  return 0;
}
int f2() {
  class C { C(); }; C c;
  class D { ~D(); }; D d;
  class E { ~E(); public: E(); }; E e;
  int g1(int a = 1); int g1(int a = 2);
  return 0;
}
struct Q { int m() { using N1::zz; return 0; } };
template<class T> struct R { int m() { using N1::zz; return 0; } };
int u() { R<int> r; Q q; return r.m() + q.m(); }
