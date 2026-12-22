extern "C" int printf(const char *, ...); enum class E { t = 5 }; namespace n { int t = 11; } int main() { n::t++; int t = 3; printf("%d %d %d\n", (int)E::t, n::t, t); }
