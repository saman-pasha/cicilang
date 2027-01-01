int printf(const char *, ...); int puts(const char *);
int a1[2] = { 1, 2 };
int b1 = a1[1];
extern const int c1[2];
int d1 = c1[0];
const int e1[2] = { 1, 2 };
int f1 = e1[2];
const volatile int g1[2] = { 1, 2 };
int h1 = g1[1];
enum { K1 = e1[1] };
int i1[e1[1]];
_Static_assert(e1[0] == 1, "x");
struct s1 { int f1 : e1[1]; };
int j1 = (&e1[0])[1];
int k1(int n1) { switch (n1) { case e1[1]: return 1; } return 0; }
const int e2[2] = { 1, 2 };
int f2 = e2[-1];
int g2 = *(e2 + 2);
const int z2[2][2] = { 1, 2, 3 };
int h2 = z2[1][2];
int i2 = z2[1][1];
int a3[2] = { 1, 2 };
int b3 = a3[1];
const int e4[2] = { 1, 2 };
int f4 = e4[2];
extern const int c5[2];
int d5 = c5[0];
struct s6 { int x6[2]; } v6 = { { 1, 2 } }; const struct s6 w6 = { { 1, 2 } };
int d6 = v6.x6[0]; int e6 = w6.x6[0]; int f6 = w6.x6[2]; int g6 = v6.x6[1] + 1;
struct s7 { int a7, b7[3]; };
enum { K7 = (long)&((struct s7 *)0)->b7[2] };
int arr7[(long)&((struct s7 *)0)->b7[1]];
_Static_assert((unsigned long)&((struct s7 *)0)->b7 == 4, "x");
struct t7 { int f7 : (int)(long)&((struct s7 *)0)->b7; };
int f7(int k7) { switch (k7) { case (int)(long)&((struct s7 *)0)->b7[1]: return 1; } return 0; }
char *p7 = (char *)&((struct s7 *)0)->b7[1];
int *q7 = &((struct s7 *)0)->b7[2] + 1;
long z7 = (char *)&((struct s7 *)0)->b7 - (char *)0;
_Bool t7 = &((struct s7 *)0)->b7;
_Bool u7 = &((struct s7 *)0)->a7;
int i7 = (int)(long)&((struct s7 *)0)->b7;
int n7 = !&((struct s7 *)0)->a7;
int go7(void) { static long l7 = (long)&((struct s7 *)8)->b7; return l7; }
int main(void) { return 0; }
