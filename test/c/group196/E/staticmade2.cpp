extern "C" int printf(const char *, ...);
struct M { const char *x, *y; M(const char *p) : x(p), y(p) {} };
M mk() { M a("p"); return a; } struct K { const char *x; }; K mk3() { K a = {"p"}; return a; }
int main() { M a = mk(); K b = mk3(); printf("%s %s\n", a.x, b.x); return 0; }
