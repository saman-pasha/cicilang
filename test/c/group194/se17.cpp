extern "C" int printf(const char *, ...); enum { t = 11 }; int main() { enum class E { t = 5 }; int r = t; if (r == t) printf("%d\n", t); auto l = [] { return t; }; printf("%d\n", l()); }
