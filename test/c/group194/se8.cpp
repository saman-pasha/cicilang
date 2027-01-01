extern "C" int printf(const char *, ...); enum class E { t = 5 }; const int t = 11; static_assert(t == 11, ""); int a[t]; int main() { printf("%d %d %d\n", (int)E::t, t, (int)sizeof a); }
