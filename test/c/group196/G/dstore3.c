/* headers of the C library that are read preprocessed, under -D and under none over one store: each build's own (1.6.196) */
#include <stdio.h>
#include <math.h>
#include <fcntl.h>
#include <netdb.h>
#ifdef _GNU_SOURCE
static int two(void) { double s, c; sincos(0.0, &s, &c); return (int)c + (int)sizeof(struct gaicb); }
#else
struct gaicb { char q[3]; };
static int two(void) { return (int)sizeof(struct gaicb); }
#endif
int main(void) { printf("%d\n", two()); return 0; }
