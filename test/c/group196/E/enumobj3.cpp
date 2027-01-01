extern "C" int printf(const char *, ...);
int main() { auto m = [] { enum { a = 40 } e = a; return a + e; }; auto n = [] { enum K { a = 7 }; return a + 0; }; auto o = [] { enum M { b = 40 } e = b; return e + 0; }; auto p = [] { { enum K { b = 7 }; return b + 0; } }; printf("%d %d %d %d\n", m(), n(), o(), p()); return 0; }
