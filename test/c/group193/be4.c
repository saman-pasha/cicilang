// FLAGS: -w
int printf(const char *, ...);
enum { A = 1, B = 2 }; int main(void) { enum { A = 5, C = A + 1 }; printf("%d %d\n", A, C); { enum { A = 7, D = A + C, B = D }; int k[A]; printf("%d %d %d %d\n", A, D, B, (int)sizeof k); } printf("%d\n", A + B); }
