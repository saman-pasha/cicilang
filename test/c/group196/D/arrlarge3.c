int printf(const char *, ...);
extern char c[(1ul << 61) - 1];
extern int d[2][1ul << 58];
unsigned long n = sizeof(char[1ul << 60]), m = sizeof c, k = sizeof d;

int main(void) { printf("%lu %lu %lu %lu\n", n, m, k, sizeof(d[0])); return 0; }
