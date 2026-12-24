// what the rule of a default argument keeps (1.6.214)
#include <string>
#include <vector>
#include <cstdio>
struct Q { int v; Q(int k) : v(k) { } };
struct R { operator int() { return 6; } };
enum E { A, B };
struct Base { int b; };
struct Derived : Base { Derived(int k) { b = k; } };
Derived d(7);
int h(int a) { return a + 1; }
double h(double a) { return a; }
typedef int (*FP)(int);
int over(int (*p)(int) = h, int k = h(3), FP q = &h, int (*r)(int) = [](int a) { return a * 2; }) { return p(k) + q(1) + r(5); }
int text(std::string s = "abc", const std::string &t = "de", int k = 'c', const char *p = 0, bool b = "x", long l = 3) { return (int)(s.size() + t.size()) + k + (p == nullptr) + b + (int)l; }
int classes(Q q = 3, const Q &r = 4, int k = R{}, Q &&s = 5) { return q.v + r.v + k + s.v; }
int enums(E e = B, int k = B, void *p = nullptr, const void *q = "a") { return e + k + (p == nullptr) + (q != nullptr); }
int bases(Base *b = &d, const Base &c = d, Base e = d) { return b->b + c.b + e.b; }
int lists(std::vector<int> v = {}, std::vector<int> w = std::vector<int>(3), int n[] = nullptr, char c = 65, unsigned u = 1) { return (int)(v.size() + w.size()) + (n == nullptr) + c + (int)u; }
int sizes(int k = sizeof(int), const char *s = __func__, float x = 1.0f / 4) { return k + (s != nullptr) + (int)(x * 8); }
template <class T> struct S {
  static const int z = 3;
  int m = 1;
  int f(int k = z, T t = T(), int *p = nullptr) { return k + (int)t + (p == nullptr) + m; }
};
struct M {
  static const int z = 3;
  int m = 2;
  int f(int k = z, int M::*p = &M::m, void (M::*q)(int, int M::*, int) = nullptr) { return k + this->*p + (q == nullptr); }
};
template <class T> int tf(T t, int k = 2, T u = T(3), const char *s = "x") { return (int)t + k + (int)u + (s != nullptr); }
int main() {
  M m;
  printf("%d %d %d %d %d %d %d\n", over(), text(), classes(), enums(), bases(), lists(), sizes());
  printf("%d %d %d\n", S<long>().f(), m.f(), tf(1.0));
  return 0;
}
