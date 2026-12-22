extern "C" int printf(const char *, ...); namespace n { int a[3] = {1, 2, 3}; } int main() { int (&w)[3] = n::a; w[1] = 8; printf("%d\n", n::a[1]); }
