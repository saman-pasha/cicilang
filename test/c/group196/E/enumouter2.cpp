extern "C" int printf(const char *, ...); constexpr int four() { return 4; } int t = 9; enum class E { t = four(), u = 8 / t }; int main() { printf("%d\n", (int) E::u); }
