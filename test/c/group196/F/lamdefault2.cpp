extern "C" int printf(const char *, ...);
int main() { auto d = [](int a, int b = 7) { return a + b; }; printf("%d %d\n", d(1), d(1, 2)); auto g = [](auto a, int b = 3) { return a + b; }; printf("%d\n", g(1)); int k = 2; auto e = [k](int a = 5) { return a * k; }; printf("%d %d\n", e(), e(3)); return 0; }
