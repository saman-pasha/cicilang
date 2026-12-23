constexpr int f(int n) { return __builtin_fabs((double)n) == 3.0 ? 1 : 1 / (n + 3); }
constexpr int x = f(-3);
int main() { return x - 1; }
