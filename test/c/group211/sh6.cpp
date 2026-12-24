int t = 9; int g(int a) { return a; } constexpr int four() { return 4; }
int main() { enum { t = four(), u = t + g(1) }; return u; }
