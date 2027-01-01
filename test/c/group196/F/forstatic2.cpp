extern "C" int printf(const char *, ...);
int f() { if (static int k = 0; k++ > 0) return k; switch (static int q = 7; q) { case 7: q++; return -1; default: return q; } }
int main() { int r = f(); r = r * 100 + f(); printf("%d %d\n", r, f()); return 0; }
