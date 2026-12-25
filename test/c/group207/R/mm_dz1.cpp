constexpr double a(double j) { return j / 0; }
constexpr int m(int j) { return j / 0; }
constexpr int m2(int j) { return j % 0; }
constexpr int m3(int *p) { return *p / 0; }
struct S { int k; constexpr S(int a) : k(a / 0) {} constexpr int f(int j) const { return j / 0 + 1; } constexpr int g() const { return k / 0; } };
constexpr int n1(int j) { return 1 / 0; }
constexpr int n2(int j) { return (1 / 0) + j; }
constexpr int n3(int j) { return j + (1 / 0); }
constexpr int n4(int j) { int k = 4; return k / 0; }
constexpr int n5(int j) { return j ? 1 / 0 : 2; }
constexpr int n6(int j) { return j / (j - j); }
constexpr int n7(int j) { return 5 / (3 - 3); }
int main() { return 0; }
