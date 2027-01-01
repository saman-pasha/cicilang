/* unused static functions of the file and of its own header, and local typedefs (1.6.214) */
static int s1(int a);
static int s2(int a, __attribute__((cold)) char *);
static int s3(int);
static int s4(void);
static int s4(void);
static inline int s5(void);
static inline int s6(void) { return 1; }
extern int s7(void); static int s8() ;
#include "wunused3.h"
int main(void) { typedef int v1; typedef int v2 __attribute__((aligned(4))); __attribute__((aligned(4))) typedef int v3; typedef struct { int a; } v4; return s4(); }
