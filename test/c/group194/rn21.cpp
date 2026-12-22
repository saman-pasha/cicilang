extern "C" int printf(const char *, ...); namespace n { int v = 1; int *p = &v; } int main() { int &h = *n::p; h++; printf("%d\n", n::v); }
