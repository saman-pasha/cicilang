// a template's arguments by their kind and count, a scoped enumeration's value for an arithmetic place, constexpr objects over what is no constant (1.6.196)
template <int N> struct T1 { }; template <class T> struct T2 { }; template <class T, class U> struct T3 { }; template <class T, int N = 3> struct T4 { };
void f1() { T1<int> a; } void f2() { T2<5> a; } void f3() { T2<int, int> a; } void f4() { T3<int> a; }
T4<int> a1; T4<int, 4> a2; T4<int, char> a3; T4<4, 4> a4; T4<> a5;
enum class E { X, Y = 3 }; int g1(E e) { int x = E::X; x = E::X; return x; } int g2(E e) { return e; } double g3(E e) { double d = e; return d; }
int x = 1; constexpr int y = x; constexpr int z = x + 1; constexpr int ok1 = 3, ok2 = ok1 + 1;
void h(int n) { constexpr int a = n; const int k = n; constexpr int b = k; static constexpr int c = 3; constexpr int d = c; }
