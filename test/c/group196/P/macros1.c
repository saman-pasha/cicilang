/* the words that a macro's body may hold, asked once a macro (1.6.196): a constant that its place does not hold, a format, an attribute,
   a specifier, each through other macros, up to six deep */
#include <stdio.h>
#define V1 300
#define V2 V1
#define V3 V2
#define V4 V3
#define WRAP(x) ((x) + V4)
#define FMT "%d\n"
#define FMT2 FMT
#define SAY(x) printf(FMT2, x)
#define DEP __attribute__((deprecated))
#define DEP2 DEP
#define ST static
#define ST2 ST
#define IGN __attribute__((nosuch))
#define IGN2 IGN
#define PLAIN(a, b) ((a) + (b))
DEP2 int old(void);
ST2 int unused1(void) { return PLAIN(1, 2); }
IGN2 int odd;
unsigned char c1 = V4;
int f1(void) { SAY("text"); return PLAIN(3, 4); }
int f2(void) { char c = V3; return c + old(); }
int f3(void) { signed char d = WRAP(1) - 0; SAY(4L); return d; }
int f4(int a) { return PLAIN(V1, 1) + (a = V2) + (a == V2); }
