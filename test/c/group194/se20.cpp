extern "C" int printf(const char *, ...); int main() { int t = 9; enum class E { t = 5 }; int s = t; printf("%d %d\n", s, (int)E::t); }
