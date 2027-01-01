struct S { int a; S() : a(0) {} S(int x) : a(x) {} };
struct P { int x, y; };
void f1(S &); void f2(P &); void f3(int &); void f4(S &, int); void f5(S &);
struct M { template <class T> static int h(T, T); static int k(S &); };
template <class T> void f(T); void f(int *, int);
void t() {
  int i = 0;
  f1({}); f1({1});
  f1({1, 2});
  f2({}); f2({1, 2});
  f2({1, 2, 3});
  f3({}); f3({1});
  f3({1, 2});
  f4({}, 1); f5({&i});
  f3({&i});
  M::h({1}, {2});
  f({1});

}
