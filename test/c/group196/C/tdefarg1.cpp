// A CLASS TEMPLATE'S DEFAULT ARGUMENT THAT NAMES THE CLASS'S OWN type, member template, static function, constant, enumerator or
// data member (1.6.214; [class.mem]/6, a complete-class context): it was `use of undeclared identifier'
extern "C" int printf(const char *, ...);
template <class T1> struct A1 { struct N1 { int v = sizeof(T1); }; static int f(N1 x = N1()) { return x.v; } };
int run1() { return A1<int>::f() - 4; }
template <class T2> struct A2 { struct N2 { int v = sizeof(T2); }; static int f(int k = sizeof(N2)) { return k; } };
int run2() { return A2<int>::f() - 4; }
template <class T3> struct A3 { struct N3 { int v = sizeof(T3); }; static int f(N3 x = {}) { return x.v; } int g(N3 x = N3{ 3 }) { return x.v; } };
int run3() { return A3<int>::f() - 4 + A3<char>().g() - 3; }
template <class T4> struct A4 { struct N4 { int v; }; int f(N4 x = N4()) { return x.v; } A4(N4 y = N4()) : w(y.v) {} int w; };
int run4() { return A4<int>().f() + A4<int>().w; }
template <class T5> struct A5 { typedef T5 N5; int f(N5 x = N5()) { return x; } int g(N5 x = N5(3)) { return x; } enum E5 { a = 5 }; int h(E5 e = E5(a)) { return e; } int i(E5 e = a) { return e; } };
int run5() { return A5<int>().f() + A5<int>().g() - 3 + A5<int>().h() - 5 + A5<int>().i() - 5; }
template <class T6> struct A6 { struct N6 { int v; N6(int k = 2) : v(k) {} }; int f(N6 x = N6()) { return x.v; } int g(N6 x = N6(3)) { return x.v; } int h(const N6 &x = N6(4)) { return x.v; } };
int run6() { return A6<int>().f() - 2 + A6<int>().g() - 3 + A6<int>().h() - 4; }
template <class T7> struct A7 { template <class U7> struct N7 { U7 v; }; int f(N7<T7> x = N7<T7>()) { return x.v; } int g(int k = N7<T7>{ 3 }.v) { return k; } };
int run7() { return A7<int>().f() + A7<int>().g() - 3; }
template <class T8> struct A8 { static int s() { return 5; } int m = 6; static constexpr int c = 7; int f(int k = s(), int j = c, int l = sizeof(m)) { return k + j + l; } };
int run8() { return A8<int>().f() - 16; }
int main() { return run1() | run2() | run3() | run4() | run5() | run6() | run7() | run8(); }
