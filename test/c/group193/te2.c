// FLAGS: -w
int printf(const char *, ...); struct S { int k[sizeof(enum { M = 5 }) + M]; int j : M; };
int f(void) { int r = _Generic((enum { A = 3 })1, int: 1, default: 2) + A; { int A = 50; r += A; } { enum { A = 6 }; r += A; } return r + A; }
int g(void) { int C = 5; { int z = sizeof(enum { C = 8 }) + C; C2: r: (void)z; return z + C; } }
int main(void) { printf("%d %d %d\n", f(), g(), (int)(sizeof(struct S) / 4)); return 0; }
