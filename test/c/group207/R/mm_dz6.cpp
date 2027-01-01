constexpr int z = 0;
constexpr int f(int z) { return 5 / z; }
struct S { int k; constexpr S(int z) : k(5 / z) {} constexpr int g(int z) const { return 5 / z; } };
struct T { int k; constexpr T(int f) : k(f / 0) {} };
int main() { constexpr S s(5); return f(5) - 1 + s.k - 1 + s.g(5) - 1; }
