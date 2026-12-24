int g(int a) { return a + 1; } int g(double a) { return 40; } template <class T> T h(T a) { return a * 2; }
int main() { auto f = []() -> int (*)(int) { return g; }; auto k = []() -> int (*)(int) { return h; }; return f()(1) + k()(2); }
