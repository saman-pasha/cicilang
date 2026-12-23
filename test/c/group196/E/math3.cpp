extern "C" int printf(const char *, ...);
int abs(int x) { return x + 5; }
double sin(double x) { return 9; }
float sqrtf(float x) { return 2 * x; }
long labs(long x) { return 77; }
double fmin(double a, double b) { return a + b; }
void *memcpy(void *a, const void *b, unsigned long n) { return 0; }
unsigned long strlen(const char *s) { return 99; }
int main() { char q[3] = "ab"; printf("%d %g %g %ld %g %lu %d\n", abs(-3), sin(0.0), sqrtf(4), labs(-1), fmin(1, 2), strlen(q), memcpy(q, "z", 1) == 0); }
