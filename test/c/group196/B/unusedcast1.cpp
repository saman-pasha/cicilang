// C++'s casts, temporaries and moves thrown away (1.6.196)
#include <utility>
enum class E : char { a, b }; struct Old { int v; Old(int); Old(int, int); }; struct P { int a; };
int f(int); int &r(int); struct D { ~D(); int x; }; struct Agg { int a, b; };
void g(int x, int *p, Old &o) {
  int(3);
  int{3};
  static_cast<int>(x);
  static_cast<E>(x);
  static_cast<void>(x); (void)x;
  int(f(1));
  static_cast<int>(f(1));
  static_cast<long>(f(1));
  (long)f(1);
  static_cast<int &>(x);
  reinterpret_cast<long *>(p);
  const_cast<const int *>(p);
  Old(3); Old(1, 2); Old{3};
  static_cast<Old>(3);
  (Old)3;
  P{1};
  D{}; D();
  static_cast<Old &>(o);
  std::move(x);
  static_cast<int &&>(x);
  Agg{1, 2};
  int();
  E{};
  dynamic_cast<Old *>(&o);
  (const int *)p;
  (int)r(1);
  *p, static_cast<int>(x);
  x ? static_cast<int>(x) : int(2);
  double(3.5);
  unsigned(x + 1);
}
