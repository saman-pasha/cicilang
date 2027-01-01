extern "C" int printf(const char *, ...); int f() { enum { t = 5 }; return t; } int t = 9; int main() { enum { w = t + 1 }; printf("%d\n", w); }
