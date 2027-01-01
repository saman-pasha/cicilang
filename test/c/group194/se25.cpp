// FLAGS: -std=c++20
extern "C" int printf(const char *, ...); enum { t = 11 }; int main() { enum class E { t = 5, w = 6 }; using E::w; printf("%d %d\n", t, (int)w); }
