int f2(void) { return 1; }
int f3(void) { return 3; }
int f3(void) __attribute__((alias("f2")));
int o1 = 1;
extern int o1 __attribute__((alias("o2")));
int o2;
int o3;
extern int o3 __attribute__((alias("o2")));
int g4(void) __attribute__((alias("f2")));
int g4(void) { return 1; }
int g5(void) __attribute__((alias("f2")));
int g5(void);
int g6(void);
int g6(void) __attribute__((alias("f2")));
int g7(void) __attribute__((alias("f2")));
int g7(void) __attribute__((alias("f2")));
extern int o4 __attribute__((alias("o2")));
int o4 = 4;
extern int o5 __attribute__((alias("o2")));
int o5;
extern int o6; extern int o6 __attribute__((alias("o2")));
static int s7(void) __attribute__((alias("f2")));
int w1(void) __attribute__((weak, alias("f2")));
