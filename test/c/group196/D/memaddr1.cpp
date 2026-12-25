extern "C" int printf(const char *, ...);
struct A { int a = 1; }; struct B { int b = 2; int f() { return b; } }; struct C : A, B { int c = 3; };
template <class K, class T> int size_of(T K::*) { return int(sizeof(K)); }
template <class T, class U> struct Same { static const int v = 0; }; template <class T> struct Same<T, T> { static const int v = 1; };
int main() {
  C x;
  int B::*p = &C::b;
  int C::*q = &C::b;
  B y; y.b = 7;
  printf("%d %d %d %d\n", x.*p, x.*q, y.*p, y.*&C::b);
  printf("%d %d\n", size_of(&C::b), size_of(&C::c));
  printf("%d %d %d\n", Same<decltype(&C::b), int B::*>::v, Same<decltype(&C::b), int C::*>::v, Same<decltype(&C::f), int (B::*)()>::v);
  int C::*m[] = {&C::a, &C::b, &C::c};
  for (int C::*e : m) printf("%d ", x.*e);
  printf("%d\n", (x.*&C::f)());
  return 0;
}
