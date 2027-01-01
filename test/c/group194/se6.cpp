extern "C" int printf(const char *, ...); namespace n { enum class E { t = 5 }; enum { t = 11 }; int f() { return t; } } int main() { printf("%d %d %d\n", (int)n::E::t, n::t, n::f()); }
