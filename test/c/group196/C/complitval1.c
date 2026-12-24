/* cicilang 1.6.214: a scalar compound literal's value and a member's of a record's in a static object's initializer */
#include <stdio.h>
struct P { char a; int b; struct { int x, y; } in; double d; char *s; int ar[2]; };
int x1 = (int){5} + 1;
int x2 = (struct P){1, 2}.b;
char x3 = (struct P){300}.a;
int x4 = (struct P){1, 2, {3, 4}}.in.y;
double x5 = (struct P){.d = 1.5}.d * 2;
char *x6 = (struct P){.s = "str"}.s;
int x7 = (struct P){.b = 1}.in.x + 7;
int x8 = -(char){65}, x9 = (unsigned char){1.5};
int xa = 1 ? (int){3} : (int){4};
float xb = (float){1} / 4;
_Bool xc = (int *)&(int){0};
int f(void) { static int a = (int){1}; static struct P s = (struct P){1, 2}; static char b[] = (char[]){"ab"}; static int c = (struct P){1, 7}.b; return a + s.b + b[0] + c; }
int main(void) { printf("%d %d %d %d %g %s %d %d %d %d %g %d %d\n", x1, x2, x3, x4, x5, x6, x7, x8, x9, xa, xb, xc, f()); return 0; }
