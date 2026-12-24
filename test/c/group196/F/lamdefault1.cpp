extern "C" int printf(const char *, ...);
int main() { auto vf = [](int n, ...) { return n; }; printf("%d\n", vf(3, 4)); auto d = [](int a, int b = 7) { return a + b; }; printf("%d %d\n", d(1), d(1, 2)); return 0; }
