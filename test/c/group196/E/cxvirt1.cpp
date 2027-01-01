struct B { int k = 1; virtual int g() const { return k; }
  constexpr virtual int f() const { return 1; }
  ~B() {}
}; struct B1 {
  constexpr ~B1() {} };
struct C { virtual constexpr int h(int);
  constexpr int i() const { return 1; } };
template <class T> struct D { virtual constexpr T t() { return 1; } };
int main() { D<int> d; return 0; }
