extern "C" int printf(const char *, ...); int t = 9; int main() { enum class E { t = 5 }; printf("%d %d\n", t, (int)E::t); }
