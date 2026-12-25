struct C1 { int a; int b; constexpr C1() : a(1) {} constexpr C1(int) {} constexpr C1(long) : a(1), b(2) {} constexpr ~C1() {} };
constexpr int g4() { int a; int b[2]; int *p; C1 c; return 1; }
constexpr int g5() { int a; int b[2]; int *p; return 1; }
int main() { return g5() - 1; }
