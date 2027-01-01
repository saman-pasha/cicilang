extern "C" int printf(const char *, ...); enum class E { t = 5 }; enum { t = 11 }; int main() { printf("%d %d\n", (int)E::t, t); }
