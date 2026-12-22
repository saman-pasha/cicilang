extern "C" int printf(const char *, ...); namespace n { enum { t = 11 }; } enum class E { t = 5 }; int main() { printf("%d %d\n", (int)E::t, n::t); }
