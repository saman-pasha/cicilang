#include <stdio.h>
int w1(void) { return 4; }
int g1(void) { return w1(); }
int v1;
int g2(void) { return v1; }
extern int v2;
int g3(void) { return v2; }
#pragma weak w3 = t3
int w3(void) { return 6; }
int g4(void) { return w3(); }
extern int v5;
int v5;
int g5(void) { return v5; }
int t1(void) { return 3; }
int t2 = 5;
int t3(void) { return 7; }
#pragma weak w1 = t1
#pragma weak v1 = t2
#pragma weak v2 = t2
#pragma weak w4 = t1
#pragma weak v5 = t2
int w4(void);
int main(void) { printf("%d %d %d %d %d %d\n", g1(), g2(), g3(), g4(), w4(), g5()); return 0; }
