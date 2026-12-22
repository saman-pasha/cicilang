extern "C" int printf(const char *, ...); namespace n { int v = 2; } int main() { int &w = n::v; w = 8; printf("%d\n", n::v); }
