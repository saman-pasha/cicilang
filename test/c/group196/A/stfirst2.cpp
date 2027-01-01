// (1.6.218) a function that an earlier declaration makes static, defined with no static
#include <stdio.h>
static int u(int);
static int k(int);
static double *mk(void);
int u(int a) { return a; }
int k(int a) { return a; }
double *mk(void) { static double d; return &d; }
static int un(void);
int un(void) { return 1; }
static int rec(int);
int (rec)(int n) { return n ? rec(n - 1) : 0; }
static void cb(void);
void (*tab[])(void) = { cb };
void cb(void) { puts("cb"); }
int main(void) {  tab[0](); *mk() = 2; printf("%g %d\n", *mk(), k(3) + u(1) + rec(4)); return 0; }
