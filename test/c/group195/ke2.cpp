extern "C" int printf(const char *, ...);
int main() { auto l = [] { enum F : int { S2 = 2 }; F e = S2; return (int)e; }; printf("%d\n", l()); return 0; }
