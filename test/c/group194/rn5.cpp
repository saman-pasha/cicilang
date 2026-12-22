extern "C" int printf(const char *, ...); namespace n { int a[3] = {1, 2, 3}; } int main() { auto &w = n::a; w[1] = 8; printf("%d %d\n", n::a[1], (int)sizeof w); }
