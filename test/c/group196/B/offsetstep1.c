#include <stddef.h>
struct in { int z; }; struct tok { long num; int a[2]; struct in in; struct in b[3]; };
int f1(void) { return (int)offsetof(struct tok, in.z.k); }
int f2(void) { return (int)offsetof(struct tok, in[0]); }
int f3(int n) { return (int)offsetof(struct tok, a[n].x); }
int f4(void) { return (int)offsetof(struct tok, num[0]); }
int f5(void) { return (int)offsetof(struct tok, b[1].z) + (int)offsetof(struct tok, b[1].z[2]); }
