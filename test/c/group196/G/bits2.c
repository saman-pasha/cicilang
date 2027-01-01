#include <stdio.h>
struct U { int a : 3; int : 0; int b : 4; int c : 5; int : 0; int d : 6; };
int main(void) { struct U u = {}; u.b = 7; u.d = 20; u.a = 3; printf("%x %x %x\n", ((int *)&u)[0], ((int *)&u)[1], ((int *)&u)[2]); return sizeof u; }
