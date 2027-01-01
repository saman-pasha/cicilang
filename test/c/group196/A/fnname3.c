#include <stdio.h>
struct s { char n[8]; };
static int z(void) { int n = sizeof __func__; static int m = sizeof(__FUNCTION__); enum { K = sizeof __func__ }; char b[sizeof __PRETTY_FUNCTION__]; return n * 1000 + m * 100 + K * 10 + (int)sizeof b; }
static int typ(void) { return _Generic(__func__, const char *: 1, char *: 2, default: 3) + 10 * _Generic(&__func__, const char (*)[4]: 1, default: 3); }
static long longer_name(void) { return sizeof __func__ / sizeof *__func__; }
int main(void) { printf("%d %d %ld\n", z(), typ(), longer_name()); return 0; }
