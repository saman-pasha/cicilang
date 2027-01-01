extern "C" int printf(const char *, ...);
namespace c0 {
struct B { int b; B() : b(1) {} }; struct S : B { int v; S(int a) : v(a) {} }; struct K { int operator+(B &) { return 1; } template <class T> int operator+(T *) { return 3; } template <class T> int operator+(const T &) { return 5; } }; int operator+(K, const S *) { return 7; } struct K2 { int operator+(int *) { return 1; } template <class T> int operator+(T *) { return 3; } }; int operator+(K2, const S &) { return 9; } int run() { K k; S s(1); K2 k2; return k + static_cast<const S &&>(s) + (k2 + s) * 10; }
}
int main(int argc, char **) {
  printf(" = %d\n", c0::run());
}
