#include <initializer_list>
struct S { int v; constexpr S(int x) : v(x) {} constexpr operator int() const { return v; } friend constexpr int get(S s) { return s.v; } friend constexpr S operator+(S a, S b) { return S(a.v + b.v); } }; struct T { int v; constexpr operator int() const; }; constexpr T::operator int() const { return v; }
constexpr S s(3); constexpr int a = s, b = get(s), c = (s + s).v; constexpr T t{5}; constexpr int d = t; static_assert(a + b + c + d == 17); constexpr auto m = [](int x) { return x + 1; }; static_assert(m(1) == 2);
int main() { return 0; }
