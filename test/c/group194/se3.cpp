extern "C" int printf(const char *, ...); enum class E { t = 5 }; namespace n { const int t = 11; } static_assert(n::t == 11, ""); int main() { printf("%d %d\n", (int)E::t, n::t); }
