[[gnu::nonnull]] int f(int *p); [[gnu::sentinel]] int v(int, ...); [[gnu::nonnull(2)]] int g(int *, int *);
int f(int *p) { int *q = p; { int *p = 0; if (p) return 1; } for (; p; p = 0) return 2; return !p; }
int f4(int *restrict p) __attribute__((nonnull)); int f4(int *p) { p++; return p && 1; }
int main(void) { f(0); v(1, 0); g(0, 0);
 v(1, 2);
 return 0; }
