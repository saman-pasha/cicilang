typedef struct { int a; } PT; union U { int a; } gu; PT gt; void vf(void); struct Q { double d; } gq[2];
int f1(int x) __attribute__((enable_if(gu, "no")));
int f2(int x) __attribute__((enable_if(gt, "no")));
int f3(int x) __attribute__((enable_if(gq[1], "no")));
int f5(int x) __attribute__((enable_if(vf(), "no")));
int f6(struct Q *x) __attribute__((enable_if(*x, "no")));
int f7(void) __attribute__((enable_if(gt, "no")));
