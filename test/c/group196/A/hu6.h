#include <stdio.h>
#include <string.h>
#include <math.h>
struct big { long a[5]; };
typedef struct { int k; char pad[9]; } __attribute__((packed)) pk;
static void one(void) { puts("one"); }
static double two(double x) { static int calls = 3; calls++; return sin(x) + calls + strlen("text"); }
static struct big three(struct big b) { b.a[0]++; return b; }
static int four(pk *p) { p->k = 4; return sizeof(pk); }
static const char *names(int i) { static const char *t[] = {"text", "one", "x"}; return t[i]; }
