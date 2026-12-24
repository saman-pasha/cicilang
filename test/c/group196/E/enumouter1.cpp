extern "C" int printf(const char *, ...); struct Q { static constexpr int s = 3; }; int t = 9; enum class E { t = 5, u = t + Q::s }; int main() { printf("%d\n", (int) E::u); }
