extern int a[];
int sz = sizeof(a);
int sy = sizeof a + 1;
int f(void) { return sizeof(a) + sizeof(int[]); }
int g(void) { static int k = sizeof(a); static unsigned long t[2] = {sizeof(int[]), 2}; return k + t[0]; }
int b[sizeof(a)];
enum { E = sizeof(int[]) };
struct S { int n; int d[]; };
int z = sizeof(struct S) + sizeof(((struct S *)0)->d);
