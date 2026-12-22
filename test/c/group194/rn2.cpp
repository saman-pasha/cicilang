extern "C" int printf(const char *, ...); int v = 2; int main() { int &w = ::v; w = 8; printf("%d\n", v); }
