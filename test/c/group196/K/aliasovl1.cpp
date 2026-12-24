// the alias of one overload has its own Itanium symbol (1.6.214): it was the bare name, and the call met the link
extern "C" int printf(const char *, ...);
int f(int a, int b) { return a * b + 1; }
int al(int, int) __attribute__((alias("_Z1fii")));
int al(int a) { return a; }
int main() { printf("%d %d\n", al(2, 3), al(4)); }
