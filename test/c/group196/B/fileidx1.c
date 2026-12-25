int arr[3];
int *q = &arr[-1];
int *q2 = &arr[4];
int *q3 = &arr[3];
struct P { int *p; int v; } pp = { &arr[-2], 3 };
int m[2][2];
int *mm = &m[1][2], *mn = &m[2][0];
int f(void) { static int *p = &arr[7]; return p != q; }
char *cq = (char *)&arr[-1];
