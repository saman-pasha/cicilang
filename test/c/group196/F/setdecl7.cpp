extern "C" int printf(const char *, ...);
int g(int x); int g(long x); double g(double x);
int o(int (*f)(int)) { return f(1); } int o(int (*f)(char)) { return 100; } int o(int) { return 7; } int o2(void *) { return 1; } int o2(int (*f)(long)) { return f(8); }
int main() { printf("%d %d\n", o(g), o2(g)); }
int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
