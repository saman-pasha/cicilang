extern "C" int printf(const char *, ...);
int v = 4;
int main() { int *p = &::v; printf("%d\n", *p); }
