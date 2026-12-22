extern "C" int printf(const char *, ...); enum { t = 11 }; int main() { enum class E { t = 5 }; enum { q = t }; int a[t]; printf("%d %d %d\n", q, (int)sizeof a, (int)E::t); }
