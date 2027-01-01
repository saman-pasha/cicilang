extern "C" int printf(const char *, ...);
int main() { double R = 0.5; int a = 1, b = 2; auto l = [] { enum M : short { R = 3 }; M r = R; return (int)sizeof(r) + r; }; auto m = [&] { enum { a = 40, z } e = z; return a + e + b; }; auto n = [=] { int t = a; { enum K { a = 7 }; t += a; } return t + a; }; printf("%d %d %d %g\n", l(), m(), n(), R); return 0; }
