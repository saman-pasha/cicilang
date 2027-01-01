template <class T> int t(T) { return 1; }
namespace m { struct B {}; template <class T, class U> int q(T, U) { return 1; } template <class T> int r(T, B) { return 1; } }
namespace n { struct A {}; template <class T> int t(T) { return 2; } template <class T, class U> int q(T, U) { return 2; } template <class T> int r(A, T) { return 2; } }
int f(n::A a, m::B b) {
  t(a);
  q(a, b);
  return r(a, b);
}
