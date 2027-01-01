extern "C" int printf(const char *, ...); int t = 9; enum class D { t = 5 }; enum { Z = t }; int main() { printf("%d\n", Z); }
