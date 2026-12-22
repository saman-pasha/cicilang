extern "C" int printf(const char *, ...); enum class E { t = 5 }; namespace n { enum { t = 11 }; } int main() { printf("%d %d\n", (int)E::t, n::t); }
