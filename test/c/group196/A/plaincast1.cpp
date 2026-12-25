// A scalar's cast to a class that has no constructor (1.6.218): functional, C's and static, each built with no word or `no conversion'; before C++20, whose parenthesized aggregates take them
struct T { int a; };
struct E { };
struct B { int x; B(const char *); B(int); };
struct D { int x; D() {} };
namespace n { struct Q { int x; double y; }; }
enum C { c1 };
int main() {
  int i = 2; const char *s = "a";
  T t = T(4);
  E(3);
  (void)(T)i;
  static_cast<T>(5);
  T(1.5);
  (void)T(s);
  n::Q q = n::Q(7);
  (void)T(c1);
  B(1);
  D d = D(3);
  T u = T{5}; T w = T(); T x = (T){6};
  return t.a + u.a + w.a + x.a;
}
