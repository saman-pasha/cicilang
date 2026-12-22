extern "C" int printf(const char *, ...); namespace n { const int t = 11; } enum class E { t = 5 }; static_assert(n::t == 11, ""); int main() { printf("%d %d\n", (int)E::t, n::t); }
