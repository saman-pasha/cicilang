#include <stdio.h>
int f(void) { _Static_assert(sizeof(printf("%s\n", 1)) == 4, "x"); return 0; }
_Static_assert(sizeof(printf("%d %d\n", 1)) == 4, "y");


#include <stdlib.h>
extern long n; extern double d;
int b = sizeof abs(d);
int b2 = sizeof(abs(d));
int a = sizeof(abs(n));
int a2 = sizeof(abs(n));

int *gp; int garr[4]; const int five = 5; int n1 = sizeof(gp) / sizeof(gp[0]);
int n2 = !3 == 5;
int n3 = sizeof(garr) / sizeof(long);
int main(void) { return 0; }
