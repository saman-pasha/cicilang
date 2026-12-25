struct S { static const int k = 0; int g; static int f(); static const int m = f(); int b : f(); };
struct A { struct B { int k; constexpr B(int j) : k(j) {} }; static constexpr B b = B(3); };
struct C { static constexpr int f(int a) { return a; } static const int m = f(2); int b : f(3); };
struct C4 { static constexpr int f(int a) { return a; } enum { E = f(4) }; };
struct C3 { static constexpr int f(int a) { return a; } int arr[f(5)]; };
struct C2 { static constexpr int f(int a) { return a; } static_assert(f(1) == 1); };
struct D { static constexpr int f() { return 1; } struct E { static constexpr int z = f(); }; };
struct F { static constexpr int f() { return 1; } int g(int a = f()) { return a; } int h = f(); static constexpr int k() { return f(); } };
template <class T> struct T1 { static constexpr int f() { return 1; } static constexpr int z = f(); }; 
constexpr int n() { return 7; } struct I { static constexpr int z = n(); static constexpr int f() { return 8; } }; struct J : I { static constexpr int z = f(); static constexpr int w = I::f(); int b : f(); };
struct K { static constexpr int f() { return 1; } static constexpr bool nx = noexcept(f()); static constexpr int s = sizeof(f()); static constexpr decltype(f()) d = 3; };
int main() { return T1<int>::z - 1; }
