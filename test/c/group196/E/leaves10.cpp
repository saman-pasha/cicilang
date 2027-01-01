extern "C" int printf(const char *, ...);
struct S { int m() { enum F { A = 2 }; F e = A; return e; } };
int main() { printf("%d\n", S().m()); }
