/* a goto into a loop whose body ends each path (the walk did not end) */
int printf(const char *, ...);
int g(int c) { if (c) goto in; return 0; for (;;) { in: return 3; } }
int w(int c) { goto in; while (c) { in: return c + 1; } return 0; }
int d(int c) { goto in; do { in: return c + 2; } while (c); return 0; }
int main(void) { printf("%d %d %d %d\n", g(0), g(1), w(1), d(2)); return 0; }
