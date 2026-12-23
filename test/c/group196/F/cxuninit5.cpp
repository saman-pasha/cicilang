int g = 1;
constexpr int f(int a) { return 1 / a; }
int k = g ? f(1) : 2;
int main() { return g ? 0 : f(0); }
