extern "C" int printf(const char *, ...);
int a(const char (&)[4]) { return 1; } int a(...) { return 2; }
int b(int (&)[3]) { return 1; } int b(double) { return 2; } int b(void *) { return 3; }
int c(const int (&)[3]) { return 1; } int c(const int (&)[4]) { return 2; }
int main() { int x[3] = {1, 2, 3}, y[4] = {1}; printf("%d %d %d %d %d\n", a("abc"), a("abcd"), b(x), c(x), c(y)); }
