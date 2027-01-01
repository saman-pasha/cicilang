// an enumerator over another of its list that no int holds (1.6.214)
enum { a = 1 }; enum class E : long long { a = 1LL << 61, b = a + 1 };
long long f() { return (long long)E::b; }
enum class W : unsigned long long { t = 1ULL << 63, u = t + 1, v }; enum class Q : long { m = -9223372036854775807L - 1, n = m + 1, o = n * 1 };
int main() { return f() == (1LL << 61) + 1 && (unsigned long long)W::v == (1ULL << 63) + 2 && (long)Q::n == -9223372036854775807L ? 0 : 1; }
