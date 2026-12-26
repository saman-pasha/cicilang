extern "C" int printf(const char *, ...);
struct S { int v; S(int x) : v(x) { if (x == 9) throw 1; } ~S() { printf("~%d ", v); } }; int g(int x) { if (x == 5) throw 2; return x; }
int f(int x) { S a(1); if (1 > 40) { g(1); S b(2); g(3); } g(x); S c(3); if (0) g(1); else g(2); while (0) { g(7); } g(x + 1); int k = 1 ? g(2) : g(3); int m = 0 && g(4); return k + g(x + 2) + m + sizeof(g(1)); }
int main() { for (int i = 1; i < 6; i++) { try { printf("r%d ", f(i)); } catch (int e) { printf("e%d ", e); } printf("\n"); } return 0; }
