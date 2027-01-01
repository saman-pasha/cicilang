extern "C" int printf(const char *, ...);
int g(int x); int g(long x); double g(double x);
int s(int (&f)(long)) { return f(5); } int s2(int (*const &f)(long)) { return f(5); } int s3(int (&&f)(int)) { return f(5); }
int main() { printf("%d %d %d\n", s(g), s2(g), s3(g)); }
int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
