int *p; long *lp; struct S { int x; } s; struct U { int y; } u; int i; double d; int a[3]; void vf(void); const int ci = 1;
int g(void) { return sizeof((struct S)i); }
