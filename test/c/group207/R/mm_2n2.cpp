struct T { int k; constexpr int m(int j) const { return j / 0 + k; } constexpr T(int a) : k(a / 0) {} };
int main() { return 0; }
