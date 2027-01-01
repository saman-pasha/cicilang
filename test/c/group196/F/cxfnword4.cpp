struct A { virtual ~A() = default; };
struct B { ~B() {} };
struct C { B b; };
struct D { constexpr D() {} D(const D &) {} };
struct E { A a; };
constexpr int f1() {
  A a;
  return 1;
}
constexpr int f2() {
  C a;
  return 1;
}
constexpr int f3() {
  static int z = 1;
  int k;
  k = 2;
  return z + k;
}
constexpr int f4(int k) {
  k++;
  static int z = 1;
  return z + k;
}
constexpr int f5(int k) {
  int m = k;
  goto l;
l:
  return m;
}
constexpr int f6() {
  E a;
  return 1;
}
constexpr int f7() { return f3() + 1; }
constexpr int f8() { D d; int *p = nullptr; return *p; }
static_assert(f1() == 1);
static_assert(f3() == 1);
constexpr int q = f2();
constexpr int f9(int n) {
  int a[3] = {1, 2, 3};
  for (int i = 0; i < 3; i++) n += a[i];
  return a[3] + n;
}
struct M { int x, y; constexpr M() : x(1) { y = 2; } constexpr M(int k) { static int q = 1; x = k; } };
union U { int a; char c; constexpr U() {} constexpr U(int k) : a(k) {} };
int main() { return 0; }
