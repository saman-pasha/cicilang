extern "C" int printf(const char *, ...); namespace m { enum class E { t = 5 }; } namespace n { enum { t = 11 }; } int main() { printf("%d %d\n", (int)m::E::t, n::t); }
