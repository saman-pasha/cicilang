#include <limits.h>
#include <signal.h>
#include <stdio.h>
#include <sys/wait.h>
#include <unistd.h>
__attribute__((noinline)) int add(int a, int b) { return a + b; }
__attribute__((noinline)) int sub(int a, int b) { return a - b; }
__attribute__((noinline)) int mul(int a, int b) { return a * b; }
__attribute__((noinline)) int neg(int a) { return -a; }
__attribute__((noinline)) int inc(int a) { ++a; return a; }
__attribute__((noinline)) int dec(int a) { a--; return a; }
__attribute__((noinline)) int plus(int a, int b) { a += b; return a; }
__attribute__((noinline)) long ladd(long a, long b) { return a + b; }
__attribute__((noinline)) unsigned uadd(unsigned a, unsigned b) { return a + b; }
__attribute__((noinline)) short sinc(short a) { a++; return a; }
__attribute__((noinline)) int more(int a) { return a + 1 > a; }
#ifdef PTR
__attribute__((noinline)) char *past(char *p, unsigned long n) { return p + n < p ? 0 : p; }
#endif
static void child(int k) {
  fflush(stdout); pid_t p = fork(); int st;
  if (p == 0) { signal(SIGILL, SIG_DFL); int r = k == 0 ? add(INT_MAX, 1) : k == 1 ? sub(INT_MIN, 1) : k == 2 ? mul(65536, 65536) : k == 3 ? neg(INT_MIN) : k == 4 ? inc(INT_MAX) : k == 5 ? dec(INT_MIN) : k == 6 ? plus(INT_MAX, INT_MAX) : k == 7 ? (int)(ladd(LONG_MAX, 1) >> 40) : k == 8 ? more(INT_MAX) : k == 9 ? (int)uadd(UINT_MAX, 2) : sinc(SHRT_MAX);
    printf("%d: %d\n", k, r); fflush(stdout); _exit(0); }
  waitpid(p, &st, 0); if (WIFSIGNALED(st)) printf("%d: signal\n", k);
}
int main(void) {
  for (int k = 0; k < 11; k++) child(k);
#ifdef PTR
  char b[4]; printf("%d\n", past(b, (unsigned long)-3) == 0);
#endif
  printf("%d %d %d %ld\n", add(1, 2), mul(-3, 4), neg(7), ladd(1, 2)); return 0; }
