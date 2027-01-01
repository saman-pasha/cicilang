extern "C" int printf(const char *, ...); enum { a = 1 }; enum class E : long long { a = 1LL << 61, b = a + 1 }; int main() { printf("%lld %lld %d\n", (long long)E::a, (long long)E::b, (int)a); }
