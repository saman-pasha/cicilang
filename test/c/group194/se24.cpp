extern "C" int printf(const char *, ...); int t() { return 4; } struct u { int k; }; int main() { enum class E { t = 5, u = 6 }; u s = {t()}; printf("%d %d\n", s.k, (int)E::u); }
