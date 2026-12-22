// FLAGS: -w
int printf(const char *, ...);
enum { C = 1, G = 2 }; int fs = sizeof(enum FE { K = 6 }) + K; int arr[sizeof(enum { N = 3 }) + N];
int f(void) { int s = sizeof(enum E { C = 9 }) + C; return s; } int g(void) { int r = (enum E { C = 9 })3 + C; { r += sizeof(enum { C = 20 }) + C; } return r * 100 + C; }
int l(void) { int t = 0; for (int i = 0; i < 2; i++) { t += (enum L { P = 7 })i + P; } if (sizeof(enum { Z = 3 }) == 4) t += Z; return t + _Alignof(enum { Y = 11 }) + Y; }
int c(void) { int v = (enum { W = 2 })1; return v + W; }
int main(void) { printf("%d %d %d %d %d %d %d %d\n", f(), g(), fs, (int)(sizeof arr / sizeof *arr), l(), c(), C, G); return 0; }
